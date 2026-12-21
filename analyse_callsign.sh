#!/usr/bin/zsh
# ------------------------------------------------------------------------------
# Script for extracting data for a specific callsign (ex: AFR002)
# And optionally outputing a colored profile of the corresponding flight
#
# Author:		Stephane Perrot
# Creation date:	November 2026
#
# ------------------------------------------------------------------------------
# NOTE: SPECIFIC zsh !
autoload -U compinit && compinit

# Let's see if we can get a palette of 256 colors
greendot=%F{green}$'\u25c9'%f
reddot=%F{red}$'\u25c9'%f
bluedot=%F{blue}$'\u25c9'%f

cyandot=%F{cyan}$'\u25c9'%f
magentadot=%F{magenta}$'\u25c9'%f
yellowdot=%F{yellow}$'\u25c9'%f

whitedot=%F{white}$'\u25c9'%f

VERSION="0.6 (18-12-2026)"

DATA_DIR=/data/oxpensky/periodic
WORKDIR=${DATA_DIR}/workdir/jsonl/callsigns/AFR/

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

function tabular_output {
    local callsign="$1"
    
    # Ca c'est la sortie de base
    for ts in $(cat /tmp/liste ); do
	\grep $callsign states_all_${ts}.jsonl
    done
}

# --------------------------------------------------------------------------------
# baro_altitude est $8
# vertical_rate est $12
#["3965b1","AFR002  ","France",1795357437,1795357438,-68.1638,43.0682,11582.4,false,209.01,239.21,0,null,11971.02,"0746",false,0]

# Extrait de la doc ds le fichier callsign_presence_by_file 
# Pour un callsign
# on fait un grep -l sur states*txt, on garde le ts, on mets en /tmp/liste

# Ensuite sois /data/opensky/periodic/workdir/jsonl/
# for cs in $(cat /tmp/liste ); do \grep AFR002 states_all_${cs}.jsonl; done

# for cs in $(cat all_cs_AFR.txt); do
# printf "%-7s " $cs ;
# for fn in states*; do
#   if grep -q "$cs" $fn; then echo -e ".\c"; else echo -e " \c"; fi;
#   done; echo;
#done | tee <this_file.txt>
# --------------------------------------------------------------------------------

function vario_colored_dotbased_output {
    local callsign="$1"

    # Ca c'est la sortie de base
    for ts in $(cat /tmp/liste ); do
	\grep $callsign states_all_${ts}.jsonl 
    done | awk -F',' '{print $12}' | while read vario
    do
     	# zsh is important hier
     	if   [[ $vario -gt 0.0 ]]; then dot=$reddot ;
        elif [[ $vario -eq 0.0 ]]; then dot=$greendot ;
        elif [[ $vario -lt 0.0 ]]; then dot=$bluedot ;
     	else dot=$magentadot ; fi
	
     	print -n -P $dot
    done
    echo
}

function altitude_colored_dotbased_output {
    local callsign="$1"

    # Ca c'est la sortie de base
    for ts in $(cat /tmp/liste ); do
	\grep $callsign states_all_${ts}.jsonl
    done | awk -F',' '{print $8}' | while read altitude
    do
	#echo $altitude

     	# zsh is important hier for floating point
     	if   [[ $altitude -lt 2000.0  ]]; then dot=$yellowdot ;
        elif [[ $altitude -lt 5000.0  ]]; then dot=$greendot ;
        elif [[ $altitude -lt 11000.0 ]]; then dot=$cyandot ;
        elif [[ $altitude -lt 12000.0 ]]; then dot=$bluedot ;
        elif [[ $altitude -lt 15000.0 ]]; then dot=$reddot ;
        elif [[ $altitude -lt 20000.0 ]]; then dot=$magentadot ;

     	else dot=$whitedot ; fi
	
     	print -n -P $dot
    done
    echo
}

# let's convert altitude 0-20000 -> 16 256
# de 123 (plus bas, plus bright) à 88 semble bien

# Actually interesting sequences would be 94 to 99 yellow/blueish
# or 88 to 93 red/blueish
# or 130 to 135 
# for alt from 0 to 13000 : divide by 2100
#for alt in $(seq 0 100 15000); do ((index=88+(alt/1000))) ; print -P %F{$index} TEST $index %f; done

# to display the max num of sequences 
#% for i in $(seq 16 255); do print -P %F{$i} TEST $i%f; done

function altitude_colored_dotbased_output_256 {
    local callsign="$1"

    # Ca c'est la sortie de base
    for ts in $(cat /tmp/liste ); do
	\grep $callsign states_all_${ts}.jsonl
    done | awk -F',' '{print $8}' | while read altitude
    do
	alt=${altitude%.*}
        ((index=130+(alt/2100)))
	# greyscale
        #((index=232+(alt/600)))
	
	dot=%F{$index}$'\u25c9'%f
     	print -n -P $dot
    done
    echo
}

# Display F M 
function fl_colored_dotbased_output_16 {
    local callsign="$1"

    # Ca c'est la sortie de base
    for ts in $(cat /tmp/liste ); do
	\grep $callsign states_all_${ts}.jsonl
    done | awk -F',' '{print $8}' | while read altitude
    do
	alt=${altitude%.*}
	if [[ $alt -gt 900 && $alt -lt 13000 ]]; then
        ((fl=))
	
	dot=%F{$index}$'\u25c9'%f
     	print -n -P $dot
    done
    echo
}


# ------------------------------------------------------------------------------
# Main
[[ $1 = "-h" ]] && usage && exit 0

[[ ! -d ${DATA_DIR} ]] && exit 2
[[ ! -d ${WORKDIR} ]]  && exit 3

CALLSIGN="$1"

cd $WORKDIR
ls -1tr states*txt | xargs \grep -l $CALLSIGN | cut -d_ -f3 > /tmp/liste

cd ${DATA_DIR}/workdir/jsonl
TMPFILE=/tmp/analcs$$

#tabular_output $CALLSIGN
#vario_colored_dotbased_output $CALLSIGN

altitude_colored_dotbased_output_256 $CALLSIGN
