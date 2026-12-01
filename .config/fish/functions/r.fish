function r --description "Resume the saved agy conversation for the current herdr pane"
    set -l conv_id (/home/Shuu/.local/bin/herdr-park resume $HERDR_PANE_ID)
    set -l rc $status
    if test $rc -eq 0 -a -n "$conv_id"
        agy --conversation "$conv_id" $argv
    else if test $rc -ne 2
        echo "Tip: run 'agy --continue' or 'agy conversations list' to pick a chat manually."
        return $rc
    end
end
