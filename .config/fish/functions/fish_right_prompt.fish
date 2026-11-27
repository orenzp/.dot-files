function kubectl_status
  set -l sep "/"
  test -n "$KUBECTL_PROMPT_SEPARATOR"; and set sep $KUBECTL_PROMPT_SEPARATOR

  set -l config "$HOME/.kube/config"
  test -n "$KUBECONFIG"; and set config $KUBECONFIG

  set -l files (string split : -- $config)
  set -l mtime (path mtime -- $files 2>/dev/null | string join ,)
  if test -z "$mtime"
    string join "" (set_color white) "no config"
    return
  end

  set -l cache_key "$config:$sep:$mtime"
  if test "$cache_key" != "$_kube_prompt_key"
    set -g _kube_prompt_key $cache_key
    set -l ctx (kubectl config current-context 2>/dev/null)
    if test $status -ne 0 -o -z "$ctx"
      set -g _kube_prompt_cache (string join "" (set_color white) "no context")
    else
      set -l ns (kubectl config view --minify -o 'jsonpath={.contexts[0].context.namespace}' 2>/dev/null)
      test -z "$ns"; and set ns default
      set -l short_ctx (string replace -r -- '-cluster-admin$' '' $ctx | string sub -l 20)
      set -g _kube_prompt_cache (string join "" (set_color red) "($short_ctx$sep$ns)")
    end
  end

  echo $_kube_prompt_cache
end

function az_status
  if not type -q az
    return
  end

  set -l az_dir "$HOME/.azure"
  test -n "$AZURE_CONFIG_DIR"; and set az_dir $AZURE_CONFIG_DIR
  set -l profile "$az_dir/azureProfile.json"

  set -l mtime (path mtime -- $profile 2>/dev/null)
  if test -z "$mtime"
    string join "" (set_color red) "logged out"
    return
  end

  set -l cache_key "$profile:$mtime"
  if test "$cache_key" != "$_az_prompt_key"
    set -g _az_prompt_key $cache_key
    set -l sub ""
    if type -q jq
      set sub (jq -r 'first((.subscriptions // [])[] | select(.isDefault == true) | .name) // empty' "$profile" 2>/dev/null)
    else
      set sub (az account show --query name -o tsv 2>/dev/null)
    end

    if test -z "$sub"
      set -g _az_prompt_cache (string join "" (set_color red) "logged out")
    else
      set -l short_sub (string sub -l 20 -- $sub)
      set -g _az_prompt_cache (string join "" (set_color --bold 50E6FF) "($short_sub)")
    end
  end

  echo $_az_prompt_cache
end

function fish_right_prompt
  echo (kubectl_status) (az_status)
end
