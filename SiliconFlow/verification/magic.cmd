:drc off
:gds read alu.gds
:load alu
:select top cell
:expand
:extract no capacitance
:extract no coupling
:extract no resistance
:extract no adjust
:extract unique
:extract all
:ext2spice lvs
:ext2spice -o magic.spice alu
:quit -noprompt
