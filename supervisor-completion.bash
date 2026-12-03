_supervisor_sh() {
	local cur=${COMP_WORDS[COMP_CWORD]}
	local prev=${COMP_WORDS[COMP_CWORD-1]}
	local prev2=${COMP_WORDS[COMP_CWORD-2]}

	local options="-c --config -f --force -h --help -n --no-color -v --version"
	local commands="start stop restart status fix lint log logs convert"
	local args="$options $commands"

	if (( COMP_CWORD == 1 )); then
		mapfile -t COMPREPLY < <(compgen -W "$args" -- "$cur")
	elif [[ "$prev2" =~ ^(start|stop|restart|status)$ ]]; then
		return 0
	else
		local app="supervisor.sh"
		local run_dir=${RUN_DIR:-/run/$app}
		local i basename name jobs

		case "$prev" in
			-c|--config)
				mapfile -t COMPREPLY < <(compgen -f -- "$cur")
				;;

			# No further completion
			-h|--help|-v|--version|fix|lint|log|logs|convert)
				return 0
				;;

			start)
				for i in "$run_dir"/*.pid; do
					basename=${i##*/}
					name="${basename:0:-4}"
					if [[ "$name" != "*" && "$name" != "$app" && -f "$i.stopped" ]]; then
						jobs+="$name "
					fi
				done
				mapfile -t COMPREPLY < <(compgen -W "$jobs" -- "$cur")
				;;

			stop|restart)
				for i in "$run_dir"/*.pid; do
					basename=${i##*/}
					name="${basename:0:-4}"
					if [[ "$name" != "*" && "$name" != "$app" && ! -f "$i.stopped" ]]; then
						jobs+="$name "
					fi
				done
				mapfile -t COMPREPLY < <(compgen -W "$jobs" -- "$cur")
				;;

			status)
				for i in "$run_dir"/*.pid; do
					basename=${i##*/}
					name="${basename:0:-4}"
					if [[ "$name" != "*" && "$name" != "$app" ]]; then
						jobs+="$name "
					fi
				done
				mapfile -t COMPREPLY < <(compgen -W "$jobs" -- "$cur")
				;;

			*)
				mapfile -t COMPREPLY < <(compgen -W "$args" -- "$cur")
				;;
		esac
	fi
	return 0
}

complete -F _supervisor_sh supervisor.sh
