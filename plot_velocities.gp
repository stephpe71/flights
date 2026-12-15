# ==============================================================================
# To plot flight altitudes numbers, aiming to check
set term qt	size 1600,1000

set title	"Velocities"

#a Adapt to actual data!
#set xrange	[2500:16000]
#set xrange	[9000:13000]

filename="velocities.dat"

plot filename  using ($2):($1) title 'velocities' with boxes

# ==============================================================================





