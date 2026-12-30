drc off
gds readonly true
gds rescale false
gds read $::env(CASE)/alu.gds
load alu
select top cell
expand
cd $::env(CASE)
extract do local
extract no capacitance
extract no coupling
extract no resistance
extract no adjust
extract unique
extract all
ext2spice lvs
ext2spice -o magic.spice
quit -noprompt
