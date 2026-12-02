# ==============================================================================
# Gnuplot 'script' uqsed to
# USe this way :
#
# Author: S. Perrot
# Date:	  Autumn 2026
#
# Beware: without autotitle, labels have to be kept in sync with
# prep_data_file.sh script
# ==============================================================================
set term qt	size 1600,1000

set title	"Number of flights by country"

set xdata	time
set timefmt	"%s"

# Very nice looking !!
#set xtics format "%b %d\n%H:%M"
set xtics format "%a %b %d\n%H:%M\n(%s)"

# Enables to take column labels from first line (1)
set key autotitle columnheader

filename="nflights_by_country_6days.dat"
#filename="nflights_by_country.dat"

plot filename using ($1 + 3600):($2) with points pt 7, \
     filename using ($1 + 3600):($3) with points, \
     filename using ($1 + 3600):($4) with points, \
     filename using ($1 + 3600):($5) with points


