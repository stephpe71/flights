#!/usr/bin/env zsh
# zsh for *(.) pattern
# -------------------------------------------------------------------------------------
# Convert data files to jsonl format 
#
# Maybe put an option to automatically:
# 1) write to the .dat file
# 2) launch gnuplot with appropriate script ?
#
# BEWARE
# grep -c seems faster than fgrep !!
# TODO
# - keep timestamps?
# 
# -------------------------------------------------------------------------------------
# Config section

# Where json outputs of nproc.get keys are supposed to be kept...

DATA_DIR=/data/opensky/periodic
DEST_DIR=/data/opensky/periodic/jsonl

VERSION="0.2 (26-11-2026)"
 
PROGNAME=$(basename $0)

# -------------------------------------------------------------------------------------
# Functions section
function usage {

    cat <<EOF

	$PROGNAME: usage:

	$PROGNAME

	$PROGNAME [-n n_days]

        # Prep a data file for gnuplot from opensky all states data
	# use with | tee filename 

	# (adapt gnuplot script accordingly ...)

EOF
}

function cleanup {
    rm -f $tmpfile
}
    
# -------------------------------------------------------------------------------------
# Main section

# Options management
[[ $1 = "-h" ]] && usage && exit 0

[[ ! -d $DATA_DIR ]] && echo "# Data directory '$DATA_DIR' not found or not accessible ..." && exit 1
[[ ! -d $DEST_DIR ]] && echo "# Dest directory '$DEST_DIR' not found or not accessible ..." && exit 2

cd $DATA_DIR

echo "# Converting data files to jsonl format ..." 1>&2

# ------------------------------------------------------------------------------
# Temporary solution: this are not calendar days
count=0
ls -1tr *(.) | while read fn
do
    tn=$(basename $fn .json)
    dest_fn=${tn}.jsonl
    dest_pn=${DEST_DIR}/${dest_fn}

    if [[ ! -r $dest_pn ]]; then
	cat $fn | jq -cM '.states | .[]' | tr -d '\[\]'> $dest_pn
	echo -e ".\c"
	((count=count+1))
    fi
done

echo
echo -e " done ($count files converted)"
echo


