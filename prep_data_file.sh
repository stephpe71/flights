#!/usr/bin/bash
# -------------------------------------------------------------------------------------
# Prep a data file for gnuplot from opensky all states data
# -------------------------------------------------------------------------------------
# Config section
# -------------------------------------------------------------------------------------

# Where json outputs of nproc.get keys are supposed to be kept...
#DATA_DIR=/var/tmp/data/opensky/periodic
DATA_DIR=/data/opensky/periodic

VERSION="0.4 (11-11-2026)"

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
[[ $1 = "-h" ]] && usage && exit 0


cd $DATA_DIR || exit 1

echo "# Generating gnuplot data from data files found under $DATA_DIR ..." 1>&2

write_header_line

ls -1tr | while read fn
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


