#!/usr/bin/perl
# ----------------------------------------------------------------------------------------------------------------------------------
# Format d'entrée
# icao24,callsign,country,time_position,last_contact,longitude,latitude,baro_altitude,on_ground,velocity,true_track,vertical_rate,\
# sensors,geo_altitude,squawk,position_source,category
# "39de4e","TVF32WX ","France",1795351679,1795351679,2.2833,48.5044,2133.6,false,126.69,290.94,-2.6,null,2110.74,"5571",false,0
# "801638","AXB2230 ","India",1795351674,1795351674,77.107,28.5643,null,true,4.89,194.06,null,null,null,"0613",false,0
# "39de4a","TVF8393 ","France",1795351678,1795351678,5.4344,43.4582,11582.4,false,214.74,341.57,-0.33,null,11681.46,"1000",false,0
# "39de4d","TVF6411 ","France",1795351679,1795351679,2.2206,48.6938,716.28,false,95.75,74.1,-4.88,null,701.04,"1000",false,0
# ----------------------------------------------------------------------------------------------------------------------------------
use strict;
use warnings FATAL => 'all';

use Time::Piece;
use List::Util qw(sum0 min max);

#my $bin_width = 3600;
my $bin_width = 86400;

# la structure clé, un tableau associatif de interval (un int ?) de nom de commmandes
my %bins;
my %country_seen;
my %callsign_seen;

# let's read
my $count = 0;
for my $line (<>) {

    my ($icao24, $callsign, $country, $time_position, $last_contact, $longitude, $latitude,
	$baro_altitude, $on_ground, $velocity, $true_track, $vertical_rate, $sensors,
	$geo_altitude, $squawk, $position_source, $category) = split ',', $line;
     
    #next if $cmd !~ /^[a-zA-Z0-9_-]+$/;
    #my $time     = Time::Piece->strptime($last_contact, "%s");

    #$bins{$interval}{$cmd}++;
    $country_seen{$country}++;
    $callsign_seen{$callsign}++;

    $count ++;
}

print "$count lines read\n";

for my $country (keys %country_seen) {
    printf "%35s: %d\n", $country, $country_seen{$country};
}

  



      
