if {![namespace exists ::IMEX]} { namespace eval ::IMEX {} }
set ::IMEX::dataVar [file dirname [file normalize [info script]]]
set ::IMEX::libVar ${::IMEX::dataVar}/libs

create_library_set -name slow_set\
   -timing\
    [list ${::IMEX::libVar}/mmmc/slow.lib]
create_rc_corner -name rc_default\
   -preRoute_res 1\
   -postRoute_res 1\
   -preRoute_cap 1\
   -postRoute_cap 1\
   -postRoute_xcap 1\
   -preRoute_clkres 0\
   -preRoute_clkcap 0\
   -T 125
create_delay_corner -name slow_corner\
   -library_set slow_set\
   -rc_corner rc_default
create_constraint_mode -name func\
   -sdc_files\
    [list /dev/null]
create_analysis_view -name slow_view -constraint_mode func -delay_corner slow_corner
set_analysis_view -setup [list slow_view] -hold [list slow_view]
