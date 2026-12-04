#!/usr/bin/env bash

# Perform some simple tests to ensure that the YAML file is parsed successfully.

set -ueo pipefail

APP="supervisor.sh"
: "${CONFIG_FILE:=supervisor.yaml}"
cd "$(dirname "$0")"
# echo "CONFIG_FILE: $(readlink -f "$CONFIG_FILE")"

# Check if 'yq' binary is available
if ! hash yq 2>/dev/null; then
	echo "Error: 'yq' binary is not available. Get it from: https://github.com/mikefarah/yq"
	echo
	exit 1
fi >&2

# Job config
# mapfile -t JOB_NAME      < <(yq -r '.jobs[].name      // ""'            "$CONFIG_FILE") # Default value is an empty string, instead of 'null'
# mapfile -t JOB_COMMAND   < <(yq -r '.jobs[].command   // ""'            "$CONFIG_FILE") # Default value is an empty string, instead of 'null'
# mapfile -t JOB_RESTART   < <(yq -r '.jobs[].restart   // "error"'       "$CONFIG_FILE") # Default value is         'error', instead of 'null'
# mapfile -t JOB_REQUIRED  < <(yq -r '.jobs[].required  // "off"'         "$CONFIG_FILE") # Default value is            'no', instead of 'null'
# mapfile -t JOB_LOGFILE   < <(yq -r '.jobs[].logfile   // "/dev/stdout"' "$CONFIG_FILE") # Default value is   '/dev/stdout', instead of 'null'
# mapfile -t JOB_AUTOSTART < <(yq -r '.jobs[].autostart // "on"'          "$CONFIG_FILE") # Default value is            'on', instead of 'null'

# Job config                                    Key            Default value instead of 'null'
mapfile -t JOB_NAME          < <(yq -r '.jobs[].name           // ""'              "$CONFIG_FILE")
mapfile -t JOB_COMMAND       < <(yq -r '.jobs[].command        // ""'              "$CONFIG_FILE")
mapfile -t JOB_AUTOSTART     < <(yq -r '.jobs[].autostart      // "on"'            "$CONFIG_FILE")
mapfile -t JOB_LOGFILE       < <(yq -r '.jobs[].logfile        // "/dev/stdout"'   "$CONFIG_FILE")
mapfile -t JOB_REQUIRED      < <(yq -r '.jobs[].required       // "off"'           "$CONFIG_FILE")
mapfile -t JOB_RESTART       < <(yq -r '.jobs[].restart        // "error"'         "$CONFIG_FILE")
mapfile -t JOB_RESTART_LIMIT < <(yq -r '.jobs[].restart_limit  // "3"'             "$CONFIG_FILE")
mapfile -t JOB_STOP_GROUP    < <(yq -r '.jobs[].stop_group     // "on"'            "$CONFIG_FILE")


_explain() {
	echo "There are at least two, that have the same name:"
	echo
	echo "  - $APP depends on 'yq' from: https://github.com/mikefarah/yq"
	echo "  - The Debian repository, for example, provides 'yq' from: https://github.com/kislyuk/yq"
	echo
}

# Check if 'yq' behaves the way it should
_show_error_and_exit() {
	if [ "$1" == "ARRAY" ]; then
		echo "Internal error: Wrong element count for array $2"
	else
		echo "Internal error: Variable '$2' is empty"
	fi
	echo
	echo "The cause for that is most likely the usage of the wrong 'yq' program."
	echo
	_explain
	exit 1
} >&2

JOB_COUNT_EXPECTED=$(grep -cP '^\s*(- )?name:' "$CONFIG_FILE" || echo "0")
JOB_COUNT=${#JOB_NAME[@]}
if (( JOB_COUNT == JOB_COUNT_EXPECTED )); then
	(( JOB_COUNT !=  ${#JOB_COMMAND[@]}       )) && _show_error_and_exit "ARRAY" "JOB_COMMAND"
	(( JOB_COUNT !=  ${#JOB_RESTART[@]}       )) && _show_error_and_exit "ARRAY" "JOB_RESTART"
	(( JOB_COUNT !=  ${#JOB_REQUIRED[@]}      )) && _show_error_and_exit "ARRAY" "JOB_REQUIRED"
	(( JOB_COUNT !=  ${#JOB_LOGFILE[@]}       )) && _show_error_and_exit "ARRAY" "JOB_LOGFILE"
	(( JOB_COUNT !=  ${#JOB_AUTOSTART[@]}     )) && _show_error_and_exit "ARRAY" "JOB_AUTOSTART"
	(( JOB_COUNT !=  ${#JOB_RESTART_LIMIT[@]} )) && _show_error_and_exit "ARRAY" "JOB_RESTART_LIMIT"
	(( JOB_COUNT !=  ${#JOB_STOP_GROUP[@]}    )) && _show_error_and_exit "ARRAY" "JOB_STOP_GROUP"
else
	echo "Error: Parsing 'supervisor.yaml' failed. $JOB_COUNT_EXPECTED jobs were expected, but the result was $JOB_COUNT." >&2
	echo >&2
	exit 1
fi

# Check if the correct 'yq' program is used
if [[ "$(yq --version 2>&1)" != "yq (https://github.com/mikefarah/yq/)"* ]]; then
	echo "Error: Wrong 'yq' program detected."
	echo
	_explain
	echo #"Debug: $(yq --version)"
	exit 1
fi >&2

echo "'yq' tests completed successfully."
echo
