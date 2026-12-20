# Journal et rapport de plantage des bots (à « source » depuis tools/bot*.sh).
# Chaque parcours garde son journal complet dans build/bot-logs/<nom>.log ; s'il échoue (erreur de
# script, plantage du moteur, délai dépassé, parcours non fini), une entrée est ajoutée à
# build/bot-logs/RAPPORT.md : cause, code de sortie, premières erreurs, 40 dernières lignes.
# La CI publie le dossier build/bot-logs en artefact quand un bot échoue.
#   journal_init <nom>        définit LOG et pose le rapport à la sortie du script
#   journal_cause <texte>     cause d'échec connue (sinon déduite du code de sortie et du journal)
# Variable BOT_LOG_DIR : autre dossier (tests).

journal_init() {
	local name="${1//[^A-Za-z0-9_.-]/_}"
	JOURNAL_NAME="$name"
	JOURNAL_DIR="${BOT_LOG_DIR:-build/bot-logs}"
	mkdir -p "$JOURNAL_DIR"
	LOG="$JOURNAL_DIR/$name.log"
	: > "$LOG"
	JOURNAL_CAUSE=""
	JOURNAL_CODE=0
	trap '_journal_exit $?' EXIT
}

journal_cause() { JOURNAL_CAUSE="$1"; }

_journal_exit() {
	local status="$1"
	[ "$status" -ne 0 ] || [ -n "$JOURNAL_CAUSE" ] || return 0
	local code="${JOURNAL_CODE:-0}"
	local cause="$JOURNAL_CAUSE"
	if [ -z "$cause" ]; then
		case "$code" in
			124) cause="délai dépassé" ;;
			134|139|132|136|137) cause="plantage du moteur (signal, code $code)" ;;
			*) cause="échec (code $status)" ;;
		esac
	fi
	if grep -qiE "handle_crash|Program crashed|Dumping the backtrace" "$LOG" 2>/dev/null; then
		cause="plantage du moteur : $cause"
	fi
	{
		echo "## $JOURNAL_NAME : $cause"
		echo
		echo "Code de sortie du jeu : $code"
		echo
		echo '```'
		grep -nE "SCRIPT ERROR|Parse Error|Failed to load script|^ERROR|handle_crash|Program crashed|BOT ÉCHEC|refusée" "$LOG" | head -15
		echo '--- fin du journal ---'
		tail -n 40 "$LOG"
		echo '```'
		echo
	} >> "$JOURNAL_DIR/RAPPORT.md"
	echo "Rapport de plantage : $JOURNAL_DIR/RAPPORT.md ($JOURNAL_NAME : $cause)" >&2
}
