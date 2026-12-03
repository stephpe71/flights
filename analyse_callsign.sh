#!/usr/bin/zsh
# ------------------------------------------------------------------------------
# Algo :

# Pour un callsign
# on fait un grep -l sur states*txt, on garde le ts, on mets en /tmp/liste

# Ensuite sois /data/opensky/periodic/workdir/jsonl/callsigns/AFR
# for cs in $(cat /tmp/liste ); do \grep AFR002 states_all_${cs}.jsonl; done

# le vario semble etre le champ $12
# ------------------------------------------------------------------------------
# NOTE: SPECIFIC zsh !
autoload -U compinit && compinit

greendot=%F{green}$'\u25c9'%f
reddot=%F{red}$'\u25c9'%f
bluedot=%F{blue}$'\u25c9'%f
cyandot=%F{cyan}$'\u25c9'%f
magentadot=%F{magenta}$'\u25c9'%f
yellowdot=%F{yellow}$'\u25c9'%f

VERSION="0.1 (03-12-2026)"

PROGNAME=$(basename $0)

# ------------------------------------------------------------------------------
# Functions
function usage {
    cat <<EOF

    $PROGNAME: usage:

    $PROGNAME callsign 

    where a callsign is a 7-8 letters flight identifier 
    in the form AFR002

    NB: workfiles have to be prepared before this script can work/be usefuk

EOF
}


# ------------------------------------------------------------------------------
# Main
[[ $1 = "-h" ]] && usage && exit 0

CALLSIGN="$1"

cd /data/opensky/periodic/workdir/jsonl/callsigns/AFR

ls -1tr states*txt | xargs \grep -l $CALLSIGN | cut -d_ -f3 > /tmp/liste

cd /data/opensky/periodic/workdir/jsonl
TMPFILE=/tmp/analcs$$

function tabular_output {
    local callsign="$1"
    
    # Ca c'est la sortie de base
    for ts in $(cat /tmp/liste ); do
	\grep $callsign states_all_${ts}.jsonl
    done
}

#["3965b1","AFR002  ","France",1795357437,1795357438,-68.1638,43.0682,11582.4,false,209.01,239.21,0,null,11971.02,"0746",false,0]
#
# Idée :
# - si on est en montée => vert
# - si on est en pallier => bleu ? ou bban
function colored_dotbased_output {
    local callsign="$1"

    # Ca c'est la sortie de base
    for ts in $(cat /tmp/liste ); do
	\grep $CALLSIGN states_all_${ts}.jsonl > $TMPFILE
    done
}

tabular_output $CALLSIGN


