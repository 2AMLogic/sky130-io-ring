* gpio-extract-probe (extracted_vsubs_grounded): tt, 27 C, nominal rails
.lib $PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.temp 27
.param vddio_v=3.30 vdd_v=1.80
.include ./gpio_extracted_bound.spice
.subckt gpio_dut A OE IE PU PD Y PAD VDDIO VDD VSS
X1 A IE OE PAD PD PU VDD VDDIO VSS Y sky130_ioring_gpio
.ends
* Sliced verbatim from sim/lib/gpio_measurements.sp (gpio_tb_out: GE.3, GE.4, GE.7)
.csparam vddio_v={vddio_v}
.csparam vdd_v={vdd_v}
Vddio vddio 0 dc {vddio_v}
Vdd vdd 0 dc {vdd_v}
Vvsubs vsubs 0 dc 0

.subckt gpio_tb_out y pad vddio vdd
Va a 0 pulse(0 {vdd_v} 5n 0.1n 0.1n 20n 1)
Voe oe 0 dc {vdd_v}
Vie ie 0 dc {vdd_v}
Vpu pu 0 dc 0
Vpd pd 0 dc 0
Cl pad 0 10p
Xd a oe ie pu pd y pad vddio vdd 0 gpio_dut
.ends

Xo y_o p_o vddio vdd gpio_tb_out

.control
set noaskquit
tran 20p 60n 0 20p
let v20 = 0.2 * vddio_v
let v80 = 0.8 * vddio_v
let hio = 0.5 * vddio_v
let hcore = 0.5 * vdd_v
meas tran tr_s trig v(p_o) val=$&v20 rise=1 targ v(p_o) val=$&v80 rise=1
meas tran tf_s trig v(p_o) val=$&v80 fall=1 targ v(p_o) val=$&v20 fall=1
let slew_r = 0.6 * vddio_v / (tr_s * 1e9)
let slew_f = 0.6 * vddio_v / (tf_s * 1e9)
echo "RESULT edge_rate_10pF row=GE.3,GE.4 tr_20_80_s=$&tr_s tf_80_20_s=$&tf_s slew_rise_V_per_ns=$&slew_r slew_fall_V_per_ns=$&slew_f stimulus_edge_s=1e-10 proposed_target=GE.3_le_3ns_corner_ss_125C_VDDIO_2p97V_and_GE.4_ge_0p8ns_corner_ff_m40C_VDDIO_3p63V"
meas tran dout_r trig v(xo.a) val=$&hcore rise=1 targ v(p_o) val=$&hio rise=1
meas tran dout_f trig v(xo.a) val=$&hcore fall=1 targ v(p_o) val=$&hio fall=1
echo "RESULT delay_output_path_10pF row=GE.7 a_rise_to_pad_rise_s=$&dout_r a_fall_to_pad_fall_s=$&dout_f a_threshold_V=$&hcore pad_threshold_V=$&hio proposed_target=le_5ns_into_10pF_corner_ss_125C_VDDIO_2p97V_VDD_1p62V"
quit
.endc
.end
