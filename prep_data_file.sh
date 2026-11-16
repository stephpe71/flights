#!/usr/bin/zsh
# -------------------------------------------------------------------------------------
# Prep. a data file for gnuplot from opensky all states data
#
# Maybe put an option to automatically:
# 1) write to the .dat file
# 2) launch gnuplot with appropriate script ?
# -------------------------------------------------------------------------------------
# Config section

# Where json outputs of nproc.get keys are supposed to be kept...
DATA_DIR=/data/opensky/periodic

VERSION="0.5 (16-11-2026)"

# FIXME: handle country names containing ' ' 
COUNTRY_NAMES="France Germany Australia China"

tmpcountries=/tmp/countries$$.txt
tmpfile=/tmp/tmp$$

# 
cat<<EOF > $tmpcountries
United Kingdom
France
Germany
Japan
EOF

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

	# and adapt gnuplot script accordingly ...

EOF
}

function cleanup {
    rm -f $tmpfile
}

# Not ready yet
# Because of blanks in names
# NB: In Gnuplot f.e. _King is rendered
# as subscript K
function write_header_line {
    #for country_name in $COUNTRY_NAMES
    echo -e "ts \c"
    cat $tmpcountries | while read country_name
    do
	tmp_name=$(echo $country_name | tr ' ' '_')
	echo -e "$tmp_name \c" 
    done
    echo
}
    
# -------------------------------------------------------------------------------------
# Main section
NDAYS=10

# Options management
[[ $1 = "-h" ]] && usage && exit 0
[[ $1 = "-n" ]] && NDAYS="$2"

cd $DATA_DIR || exit 1

echo "# Generating gnuplot data from data files found under $DATA_DIR ..." 1>&2

write_header_line

# ------------------------------------------------------------------------------
# # Doesn't work
# #echo "cmd=/usr/bin/date --date=\"now -$NDAYS days\" '+%b %_d'"
# date_arg="now -$NDAYS days"
# REF_DATE="$(/usr/bin/date -d \"$date_arg\" '+%b %_d')"
# #REF_DATE="Nov 13"
# REF_DATE="${REF_DATE}"
# exit
# # The following line for no date treatment
# #ls -1tr | while read fn

# # Works OK
# ls -ltr | fgrep "$REF_DATE" | awk '{print $9}' | while read fn
# ------------------------------------------------------------------------------
# Temporary solution: this are not calendar days

find . -type f -mtime -$NDAYS | sort -n | while read fn
do
    tn=$(basename $fn .json)
    ts=${tn##*_}
    
    echo -e "$ts \c"
    cat $fn | jq -cM '.states | .[]' > $tmpfile

    # on fait une boucle sur les noms
    #for country_name in $COUNTRY_NAMES
    cat $tmpcountries | while read country_name
    do
	cat $tmpfile | grep -F -c "$country_name" | while read count
	do
	    echo -e "$count \c"
	done
    done
    echo 
done

[[ -z $DEBUG ]] && cleanup


