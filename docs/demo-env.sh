# docs/demo-env.sh — sourced by the demo scripts. Puts the demo in a home of its own:
# no saved machines, no plugins, no sessions of yours. HERDR_BIN picks the Herdr binary.
# Fail closed: no state dir, no demo. Builtins only (read, export -p), no external commands.
state=
{ [ -f /tmp/.lagom-demo-statedir ] && read -r state < /tmp/.lagom-demo-statedir; } 2>/dev/null || state=
case "$state" in /?*) [ -d "$state" ] || state= ;; *) state= ;; esac
if [ -z "$state" ]; then echo "demo-env: no demo state dir (run demo-setup.sh first)" >&2; return 1; fi
# Clear inherited HERDR_* (keep HERDR_BIN, HERDR_SPINNER_NODE): enumerate with the `export -p` builtin.
_exp=$(export -p 2>/dev/null)
case "$_exp" in *PATH*) ;; *) echo "demo-env: cannot list the environment, aborting" >&2; return 1 ;; esac
_nl='
'
_rest=$_exp
while [ -n "$_rest" ]; do
  _line=${_rest%%"$_nl"*}
  case "$_rest" in *"$_nl"*) _rest=${_rest#*"$_nl"} ;; *) _rest= ;; esac
  _line=${_line#export }; _line=${_line#declare -x }; _line=${_line#typeset -x }; _line=${_line#-x }
  case "$_line" in HERDR_*) _n=${_line%%=*}; case "$_n" in HERDR_BIN|HERDR_SPINNER_NODE) ;; *[!A-Za-z0-9_]*) ;; *) unset "$_n" ;; esac ;; esac
done
unset _exp _nl _rest _line _n
# Pin both sockets inside the state dir (the path Herdr uses by default with the demo HOME).
HERDR_SOCKET_PATH="$state/home/.config/herdr/herdr.sock"; export HERDR_SOCKET_PATH
HERDR_CLIENT_SOCKET_PATH="$state/home/.config/herdr/herdr-client.sock"; export HERDR_CLIENT_SOCKET_PATH
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME
HOME="$state/home"; export HOME
XDG_RUNTIME_DIR="$state/run"; export XDG_RUNTIME_DIR
HERDR_CONFIG_PATH="$state/config.toml"; export HERDR_CONFIG_PATH
PATH="$state/bin:$PATH"; export PATH       # `herdr` here is the binary the demo runs
h() { "$state/bin/herdr" "$@"; }
# "done" only shows once a client is attached: say working, then idle, again.
mark_done() { sleep 3; while read -r pane agent; do h pane report-agent "$pane" --source demo --agent "$agent" --state working; done < "$state/done"; sleep 1
              while read -r pane agent; do h pane report-agent "$pane" --source demo --agent "$agent" --state idle; done < "$state/done"; }
