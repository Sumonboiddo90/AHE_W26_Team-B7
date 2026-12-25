# Source inside an open Vivado project. Single external 100 MHz clock.
if {[info exists direct]} {create_bd_design -dir $out processor} else {create_bd_design processor}
proc ip {name type args} {
    set cell [create_bd_cell -type ip -vlnv xilinx.com:ip:$type:* $name]
    if {[llength $args]} {set_property -dict $args $cell}
}
proc bus {a b} {connect_bd_intf_net [get_bd_intf_pins $a] [get_bd_intf_pins $b]}
proc wirepins {src args} {
    foreach p $args {connect_bd_net $src [get_bd_pins $p]}
}
set clk [create_bd_port -dir I -type clk -freq_hz 100000000 clk]
set rn [create_bd_port -dir I -type rst resetn]
set_property CONFIG.POLARITY ACTIVE_LOW $rn
set_property CONFIG.ASSOCIATED_RESET resetn $clk
ip mb microblaze CONFIG.C_D_AXI 1 CONFIG.C_USE_BARREL 1 CONFIG.C_DEBUG_ENABLED 1 CONFIG.C_USE_HW_MUL 1
ip debug mdm
bus mb/DEBUG debug/MBDEBUG_0
ip rst proc_sys_reset
ip one xlconstant CONFIG.CONST_VAL 1
wirepins $rn rst/ext_reset_in
wirepins [get_bd_pins one/dout] rst/dcm_locked
wirepins [get_bd_pins debug/Debug_SYS_Rst] rst/mb_debug_sys_rst
wirepins [get_bd_pins rst/mb_reset] mb/Reset
wirepins $clk rst/slowest_sync_clk mb/Clk
ip ram blk_mem_gen CONFIG.Memory_Type True_Dual_Port_RAM CONFIG.use_bram_block BRAM_Controller
foreach side {I D} port {A B} {
    ip lmb$side lmb_v10
    ip mem$side lmb_bram_if_cntlr CONFIG.C_ECC 0
    bus mb/${side}LMB lmb$side/LMB_M
    bus lmb$side/LMB_Sl_0 mem$side/SLMB
    bus mem$side/BRAM_PORT ram/BRAM_PORT$port
    wirepins $clk lmb$side/LMB_Clk mem$side/LMB_Clk
    wirepins [get_bd_pins rst/bus_struct_reset] lmb$side/SYS_Rst mem$side/LMB_Rst
    set space [expr {$side eq "I" ? "Instruction" : "Data"}]
    assign_bd_address -offset 0 -range 128K -target_address_space [get_bd_addr_spaces mb/$space] [get_bd_addr_segs mem$side/SLMB/Mem]
}
ip gpio axi_gpio CONFIG.C_IS_DUAL 1 CONFIG.C_ALL_OUTPUTS 1 CONFIG.C_GPIO_WIDTH 32 CONFIG.C_ALL_INPUTS_2 1 CONFIG.C_GPIO2_WIDTH 32
ip timer axi_timer
foreach name {command status} dir {O I} pin {gpio_io_o gpio2_io_i} {
    connect_bd_net [create_bd_port -dir $dir -from 31 -to 0 $name] [get_bd_pins gpio/$pin]
}
ip fabric smartconnect CONFIG.NUM_SI 1 CONFIG.NUM_MI [expr {2+$accel}]
bus mb/M_AXI_DP fabric/S00_AXI
bus fabric/M00_AXI gpio/S_AXI
bus fabric/M01_AXI timer/S_AXI
wirepins $clk fabric/aclk gpio/s_axi_aclk timer/s_axi_aclk
set nr [get_bd_pins rst/peripheral_aresetn]
wirepins $nr fabric/aresetn gpio/s_axi_aresetn timer/s_axi_aresetn
if {$accel} {
    create_bd_cell -type ip -vlnv xilinx.com:hls:b7_fft:* hwfft
    bus fabric/M02_AXI hwfft/s_axi_control
    wirepins $clk hwfft/ap_clk
    wirepins $nr hwfft/ap_rst_n
    assign_bd_address -offset 0x44A00000 -range 64K [get_bd_addr_segs hwfft/s_axi_control/*]
}
assign_bd_address -offset 0x40000000 -range 64K [get_bd_addr_segs gpio/S_AXI/*]
assign_bd_address -offset 0x41C00000 -range 64K [get_bd_addr_segs timer/S_AXI/*]
validate_bd_design
save_bd_design
if {[get_property CONFIG.C_EXT_RESET_HIGH [get_bd_cells rst]] != 0} {error "Expected active-low reset"}
if {[info exists direct]} {set_property synth_checkpoint_mode None [get_files processor.bd]}
generate_target all [get_files processor.bd]
