# Push active Kubernetes context/namespace into the cmux sidebar status pill.
# Only runs when inside cmux and only refreshes when kubeconfig changes (zero prompt lag).
if status is-interactive; and set -q CMUX_WORKSPACE_ID; and type -q kubectl
    set -g __cmux_k8s_last_mtime ""

    function __cmux_k8s_sync --on-event fish_prompt
        set -l kube_cfg "$HOME/.kube/config"
        if set -q KUBECONFIG; and test -n "$KUBECONFIG"
            set kube_cfg (string split ":" -- "$KUBECONFIG")[1]
        end
        test -f "$kube_cfg"; or return

        set -l mtime (stat -f %m "$kube_cfg" 2>/dev/null; or stat -c %Y "$kube_cfg" 2>/dev/null)
        if test "$mtime" = "$__cmux_k8s_last_mtime"
            return
        end
        set -g __cmux_k8s_last_mtime "$mtime"

        set -l cmux_bin ""
        if set -q CMUX_BUNDLED_CLI_PATH; and test -x "$CMUX_BUNDLED_CLI_PATH"
            set cmux_bin "$CMUX_BUNDLED_CLI_PATH"
        else if test -x /Applications/cmux.app/Contents/Resources/bin/cmux
            set cmux_bin /Applications/cmux.app/Contents/Resources/bin/cmux
        else if type -q cmux
            set cmux_bin (command -v cmux)
        else
            return
        end

        fish -c "
            set -l ctx (kubectl config current-context 2>/dev/null)
            test -n \"\$ctx\"; or exit 0
            set -l ns (kubectl config view --minify --output 'jsonpath={..namespace}' 2>/dev/null)
            test -n \"\$ns\"; or set ns default
            '$cmux_bin' set-status k8s \"\$ctx/\$ns\" --icon cube --color '#326CE5' --priority 50 >/dev/null 2>&1
        " &
        disown 2>/dev/null
    end
end
