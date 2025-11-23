//---------------------------------------------------------------------------
// DUT - Mini project 
//---------------------------------------------------------------------------
// `include "common.vh"
`include "/mnt/ncsudrive/k/kgowris2/HW6/rtl/common/common.vh"


module MyDesign(
//---------------------------------------------------------------------------
//System signals
  input wire reset_n                      ,  
  input wire clk                          ,

//---------------------------------------------------------------------------
//Control signals
  input wire dut_valid                    , 
  output wire dut_ready                   ,

//---------------------------------------------------------------------------
//input SRAM interface
  output wire                           dut__tb__sram_input_write_enable  ,
  output wire [`SRAM_ADDR_RANGE     ]   dut__tb__sram_input_write_address ,
  output wire [`SRAM_DATA_RANGE     ]   dut__tb__sram_input_write_data    ,
  output wire [`SRAM_ADDR_RANGE     ]   dut__tb__sram_input_read_address  , 
  input  wire [`SRAM_DATA_RANGE     ]   tb__dut__sram_input_read_data     ,     

//weight SRAM interface
  output wire                           dut__tb__sram_weight_write_enable  ,
  output wire [`SRAM_ADDR_RANGE     ]   dut__tb__sram_weight_write_address ,
  output wire [`SRAM_DATA_RANGE     ]   dut__tb__sram_weight_write_data    ,
  output wire [`SRAM_ADDR_RANGE     ]   dut__tb__sram_weight_read_address  , 
  input  wire [`SRAM_DATA_RANGE     ]   tb__dut__sram_weight_read_data     ,     

//result SRAM interface
  output wire                           dut__tb__sram_result_write_enable  ,
  output wire [`SRAM_ADDR_RANGE     ]   dut__tb__sram_result_write_address ,
  output wire [`SRAM_DATA_RANGE     ]   dut__tb__sram_result_write_data    ,
  output wire [`SRAM_ADDR_RANGE     ]   dut__tb__sram_result_read_address  , 
  input  wire [`SRAM_DATA_RANGE     ]   tb__dut__sram_result_read_data          

);

localparam inst_sig_width = 52;
localparam inst_exp_width = 11;
localparam inst_ieee_compliance = 1;

// reg [`SRAM_DATA_RANGE     ] inst_a;
// reg [`SRAM_DATA_RANGE     ] inst_b;

wire [7: 0] status_inst;
reg [`SRAM_DATA_RANGE     ] z_fp_mac;

reg [15:0] dut__tb__sram_input_write_enable_r;
reg [`SRAM_ADDR_RANGE     ] dut__tb__sram_input_read_address_r;


reg [15:0] dut__tb__sram_weight_write_enable_r;
reg [`SRAM_ADDR_RANGE     ] dut__tb__sram_weight_read_address_r;


reg dut__tb__sram_result_write_enable_r;
reg [`SRAM_ADDR_RANGE     ] dut__tb__sram_result_write_address_r;

reg [`SRAM_DATA_RANGE     ] dut__tb__sram_result_write_data_r;
reg rwe_sig;

reg [2:0] i_address_signal, w_address_signal;
reg [`SRAM_DATA_RANGE     ] accum;
//reg [1:0] mul;
reg [1:0] accum_sig;
// reg first_mul;

reg [1:0] elem_counter_sig;
reg [`SRAM_DATA_RANGE     ] elem_counter;

reg [1:0] r_address_sig;
//reg [1:0] r_write_sig;

// wire first_mul;
//  always@(*) begin
//  first_mul = (i_address_signal == 1) & (w_address_signal == 1);
//  end
//  reg [`SRAM_DATA_RANGE     ] temp_z;
//  assign z_fp_mac = temp_z;

reg [1:0] dimension_sig;

reg  [15:0] a_row, a_col, b_row, b_col;

reg [4:0] state, next_state;
reg dut_ready_r;

// check if element counter reached its max value using a_col_end_sig
wire   a_col_end_sig;
assign a_col_end_sig = (elem_counter == a_col);

reg [`SRAM_DATA_RANGE     ] b_col_counter; // column counter
// to check if all B_matrix elements are done for 1 row in A
reg [`SRAM_DATA_RANGE     ] col_counter_max;
assign col_counter_max = (b_col_counter == b_col);
reg [1:0] col_counter_sig;

// same precedure for the no. of columns of a.
reg [1:0] row_counter_sig;
reg [`SRAM_DATA_RANGE     ] a_row_counter;
reg row_counter_max;
assign row_counter_max = (a_row_counter == (a_row - 1));

localparam s0 = 1'b0;
localparam s1 = 1'b1;
localparam s2 = 2'b10;
localparam s3 = 2'b11;
localparam s4 = 3'b100;
localparam s5 = 3'b101;
localparam s6 = 3'b110;
localparam s7 = 3'b111;
localparam s8 = 4'b1000;
localparam s9 = 4'b1001;
localparam s10 = 4'b1010;
localparam s11 = 4'b1011;
localparam s12 = 4'b1100;
localparam s13 = 4'b1101;
localparam s14 = 4'b1110;
// localparam s15 = 4'b1111;
// localparam s16 = 5'b10000;
// localparam s17 = 5'b10001;
// localparam s18 = 5'b10010;
// localparam s19 = 5'b10011;


always@(*) begin 

case (state)
  s0 : begin
    next_state = dut_valid ? s1 : s0;
      i_address_signal = 1'b0;
      w_address_signal = 1'b0;
      dimension_sig = 1'b0;
      dut_ready_r = 1'b1;
      rwe_sig = 1'b0;
      accum_sig = 1'b0;
      // mul = 1'b0;
      elem_counter_sig = 2'b00;
      col_counter_sig = 2'b00;
      row_counter_sig = 2'b00;
      // r_write_sig = 2'b00;
      r_address_sig = 2'b00;
    end
  s1 : begin
    next_state =s2;
      i_address_signal = 1'b0;
      w_address_signal = 1'b0;
      dimension_sig = 1'b1;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      accum_sig = 1'b0;
      // mul = 1'b0;
      elem_counter_sig = 2'b00;
      col_counter_sig = 2'b00;
      row_counter_sig = 2'b00;
      r_address_sig = 2'b00;
      // r_write_sig = 2'b00;
    end
   
  s2: begin
    next_state = s3;
      i_address_signal = 2'b01;
      w_address_signal = 2'b01;
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      accum_sig = 1'b0;
      rwe_sig = 1'b0;
      // mul = 1'b0;
      elem_counter_sig = 2'b00;
      col_counter_sig = 2'b00;
      row_counter_sig = 2'b00;
      r_address_sig = 2'b00;
      // r_write_sig = 2'b00;
    end
  s3: begin
    next_state = s4;
      i_address_signal = 2'b11;
      w_address_signal = 2'b11;
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      accum_sig = 2'b10;
      // mul = 1'b0;
      elem_counter_sig = 2'b10;
      col_counter_sig = 2'b10;
      row_counter_sig = 2'b10;
      r_address_sig = 2'b00;
      // r_write_sig = 2'b00;
    end
  s4: begin
    next_state = s5;
      i_address_signal = 2'b11;
      w_address_signal = 2'b11;
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      accum_sig = 2'b10;
      // mul = 1'b1;
      elem_counter_sig = 2'b01;
      col_counter_sig = 2'b10;
      row_counter_sig = 2'b10;
      // r_write_sig = 2'b00;
      r_address_sig = 2'b10;
    end
  s5: begin 
      next_state = s6;
      i_address_signal = 2'b10;
      w_address_signal = 2'b10;
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      accum_sig = 2'b10;  
      // mul = 2'b10;
      elem_counter_sig = 2'b10;
      col_counter_sig = 2'b10;
      row_counter_sig = 2'b10;
      r_address_sig = 2'b10;
      // r_write_sig = 2'b00;
  end
/////////////////////////////////////////////////
// END_OF_A_COLUMN_CHECK STATE
  s6: begin 
      i_address_signal = 2'b11;
      w_address_signal = 2'b11;
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      accum_sig = 2'b01;
      // mul = 2'b10;
      
      // r_write_sig = 2'b00;
      r_address_sig = 2'b10;
      
      // next_state = s0;
      if(a_col_end_sig) begin
        next_state = s7;
        elem_counter_sig = 2'b00;
        col_counter_sig = 2'b10;
        row_counter_sig = 2'b10;
      end
      else begin
        elem_counter_sig = 2'b10;
        col_counter_sig = 2'b10;
        row_counter_sig = 2'b10;
        next_state = s4;
       end
  end
  //////////////////////////////////////////////
  s7 : begin                                        // Z_FP_MAC RESULT WILL BE AVAILABLE IN THIS STATE.
      i_address_signal = 2'b11;
      w_address_signal = 2'b11;
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      accum_sig = 2'b10;
      elem_counter_sig = 2'b10;
      col_counter_sig = 2'b10;
      row_counter_sig = 2'b10;
      r_address_sig = 2'b10; ///RESULT SRAM ADDRESS IS INCREMENTED HERE.
      // r_write_sig = 2'b00;
      
      next_state = s8;
  end
  s8: begin 
      i_address_signal = 2'b11;
      w_address_signal = 2'b11;
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b1;
      accum_sig = 2'b10;
      elem_counter_sig = 2'b10;
      col_counter_sig = 2'b10;
      row_counter_sig = 2'b10;
      r_address_sig = 2'b10;

      // r_write_sig = 2'b00;

      next_state = s9;
  end
  s9: begin 
      i_address_signal = 3'b100;
      w_address_signal = 2'b10;
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      accum_sig = 2'b10;
      elem_counter_sig = 2'b10;
      col_counter_sig = 2'b10;
      row_counter_sig = 2'b10;
      r_address_sig = 2'b10;

      // r_write_sig = 2'b01;
      next_state = s10;
  end
  s10: begin 
      
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      
      elem_counter_sig = 2'b10;
      //col_counter_sig = 2'b10;
      r_address_sig = 2'b01;  
     if(col_counter_max) begin 
        i_address_signal = 3'b11;
        w_address_signal = 2'b01;
        col_counter_sig = 2'b00;
        row_counter_sig = 2'b10;
        accum_sig = 2'b10;
        next_state = s11;
      end
      else begin 
        i_address_signal = 2'b11;
        w_address_signal = 2'b11;
        next_state = s4;
        accum_sig = 2'b00;
        col_counter_sig = 2'b01;
        row_counter_sig = 2'b10;
      end
      // r_write_sig = 2'b01;
      //next_state = s0;
  end

  s11: begin 
      dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      elem_counter_sig = 2'b10;

        i_address_signal = 2'b11;
        w_address_signal = 2'b11;
        col_counter_sig = 2'b10;
        // row_counter_sig = 2'b10;
        accum_sig = 2'b00;
        r_address_sig = 2'b10;
        
        if(row_counter_max) begin 
        next_state = s0;
        row_counter_sig = 2'b00;
        end
        else begin 
          row_counter_sig = 2'b01;   // ROW_COUNTER_SIG IS HIGH AT S11.
          next_state = s12;
        end
  end
  s12: begin 

    dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      elem_counter_sig = 2'b10;

        i_address_signal = 2'b11;
        w_address_signal = 2'b11;
        col_counter_sig = 2'b10;
        // row_counter_sig = 2'b10;        // a_row_counter is increamented in s12 
        accum_sig = 2'b10;
        r_address_sig = 2'b10;
        row_counter_sig = 2'b10;
        next_state = s13;
  end

  s13: begin 
    dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      elem_counter_sig = 2'b10;
                                          // INPUT SRAM ADDRESS'S [ROW_COUNTER * A_COLUMN + 1] OPERATION IS DONE.
        i_address_signal = 3'b100;
        w_address_signal = 2'b11;
        col_counter_sig = 2'b10;
        // row_counter_sig = 2'b10;
        accum_sig = 2'b10;
        r_address_sig = 2'b10;
        row_counter_sig = 2'b10;
        next_state = s14;
  end
  s14: begin 
    dimension_sig = 2'b10;
      dut_ready_r = 1'b0;
      rwe_sig = 1'b0;
      elem_counter_sig = 2'b10;
                                          // ADDRESS REFLECTED IN S15. NOW THE READ_DATA_OUT WILL BE REFLECTED IN S4
        i_address_signal = 3'b011;
        w_address_signal = 2'b11;
        col_counter_sig = 2'b10;
        // row_counter_sig = 2'b10;
        accum_sig = 2'b10;
        r_address_sig = 2'b10;
        row_counter_sig = 2'b10;
        next_state = s4;
  end
endcase

end
 
assign dut_ready = dut_ready_r;

always@(posedge clk) begin 
  if(!reset_n) 
    state <= s0;
    else
    state <= next_state;
end

always@(posedge clk) begin 
if(!reset_n) begin 
  dut__tb__sram_input_read_address_r <=0;
end else begin
if(i_address_signal==3'b000) 
dut__tb__sram_input_read_address_r <= `SRAM_ADDR_WIDTH'd0;
else if(i_address_signal == 3'b001)
dut__tb__sram_input_read_address_r <= `SRAM_ADDR_WIDTH'd1;
else if(i_address_signal == 3'b010)
dut__tb__sram_input_read_address_r <= dut__tb__sram_input_read_address_r + `SRAM_ADDR_WIDTH'd1;
else if(i_address_signal == 3'b011)
dut__tb__sram_input_read_address_r <= dut__tb__sram_input_read_address_r;
else if(i_address_signal == 3'b100)
dut__tb__sram_input_read_address_r <= a_row_counter * a_col + 32'h1;
else
dut__tb__sram_input_read_address_r <= dut__tb__sram_input_read_address_r;
end
end

assign dut__tb__sram_input_read_address = dut__tb__sram_input_read_address_r;

always@(posedge clk) begin 
if(!reset_n) begin 
  dut__tb__sram_weight_read_address_r <= `SRAM_ADDR_WIDTH'd0;
end else begin
if(w_address_signal==2'b00) 
dut__tb__sram_weight_read_address_r <= 0;
else if(w_address_signal == 2'b01)
dut__tb__sram_weight_read_address_r <= 1;
else if(w_address_signal == 2'b10)
dut__tb__sram_weight_read_address_r <= dut__tb__sram_weight_read_address_r + `SRAM_ADDR_WIDTH'd1;
else if(w_address_signal == 2'b11)
dut__tb__sram_weight_read_address_r <= dut__tb__sram_weight_read_address_r;
end
end

assign dut__tb__sram_weight_read_address = dut__tb__sram_weight_read_address_r;

always@(posedge clk) begin 
  if(!reset_n) begin 
    a_row <= 0;
    a_col <= 0;
    b_row <= 0;
    b_col <= 0; 
  end else begin
  if(dimension_sig == 1'b0) begin 
    a_row <= 0;
    a_col <= 0;
    b_row <= 0;
    b_col <= 0;  
    end
  else if(dimension_sig == 1'b1) begin 
    a_row <= tb__dut__sram_input_read_data[31:16];
    a_col <= tb__dut__sram_input_read_data[15:0];
    b_row <= tb__dut__sram_weight_read_data[31:16];
    b_col <= tb__dut__sram_weight_read_data[15:0];
  end
  else if(dimension_sig == 2'b10) begin 
    a_row <= a_row;
    a_col <= a_col;
    b_row <= b_row;
    b_col <= b_col;
  end
  end
end

always@(posedge clk) begin 

  if(!reset_n) begin 
    dut__tb__sram_input_write_enable_r <= 0;
    dut__tb__sram_weight_write_enable_r <= 0;
    dut__tb__sram_result_write_enable_r <= 0;
  end
  else begin
  if(rwe_sig == 1'b0) begin 
    dut__tb__sram_input_write_enable_r <= 0;
    dut__tb__sram_weight_write_enable_r <= 0;
    dut__tb__sram_result_write_enable_r <= 0;
  end
  else begin 
    dut__tb__sram_input_write_enable_r <= 0;
    dut__tb__sram_weight_write_enable_r <= 0;
    dut__tb__sram_result_write_enable_r <= 1;
  end
  end

end
assign dut__tb__sram_input_write_enable = dut__tb__sram_input_write_enable_r;
assign dut__tb__sram_weight_write_enable = dut__tb__sram_weight_write_enable_r;
assign dut__tb__sram_result_write_enable = dut__tb__sram_result_write_enable_r;

always@(posedge clk) begin 

  if(!reset_n) begin 
    accum <= `SRAM_DATA_WIDTH'b0;
  end
else begin
if(accum_sig == 2'b00) begin 
accum <= `SRAM_DATA_WIDTH'b0;
end
else if(accum_sig == 2'b01)
accum <= z_fp_mac;    
else if(accum_sig == 2'b10)
accum <= accum;
else
accum <= accum;
end
end

// element counter datapath
always@(posedge clk) begin 

  if(!reset_n) begin 
    elem_counter <= `SRAM_DATA_WIDTH'b0;
  end
  else begin
  case (elem_counter_sig)
    2'b00 : elem_counter <= `SRAM_DATA_WIDTH'b1;
    2'b01 : elem_counter <= elem_counter + `SRAM_DATA_WIDTH'b1;
    2'b10 : elem_counter <= elem_counter;
  endcase
  end
end

always@(posedge clk) begin 

  if(!reset_n) begin 
    dut__tb__sram_result_write_address_r <= `SRAM_ADDR_WIDTH'b0;
  end else begin
  case (r_address_sig)
  2'b00 :  dut__tb__sram_result_write_address_r <= `SRAM_ADDR_WIDTH'b0;
  2'b01 :  dut__tb__sram_result_write_address_r <= dut__tb__sram_result_write_address_r + `SRAM_ADDR_WIDTH'b1;
  2'b10 :  dut__tb__sram_result_write_address_r <= dut__tb__sram_result_write_address_r;
  default : dut__tb__sram_result_write_address_r <= dut__tb__sram_result_write_address_r;
  endcase
  end
end

assign dut__tb__sram_result_write_address = dut__tb__sram_result_write_address_r;

always@(posedge clk) begin 

if(!reset_n)
  dut__tb__sram_result_write_data_r <= `SRAM_DATA_WIDTH'b0;
  else
  dut__tb__sram_result_write_data_r <= (rwe_sig) ? z_fp_mac : `SRAM_DATA_WIDTH'b0;
end

assign dut__tb__sram_result_write_data = dut__tb__sram_result_write_data_r;

always@(posedge clk) begin 

    if(!reset_n) begin 
      b_col_counter <= `SRAM_DATA_WIDTH'h0;
    end
    else begin 
    case (col_counter_sig) 
    2'b00 : b_col_counter <= `SRAM_DATA_WIDTH'h1;
    2'b01 : b_col_counter <= b_col_counter + `SRAM_DATA_WIDTH'h1;
    2'b10 : b_col_counter <= b_col_counter;
    default : b_col_counter <= b_col_counter;
    endcase
    end
end

always@(posedge clk) begin 

  if(!reset_n) begin 
    a_row_counter <= `SRAM_DATA_WIDTH'h0;
  end
  else begin 
  case(row_counter_sig)
  2'b00 : a_row_counter <= `SRAM_DATA_WIDTH'h0;
  2'b01 : a_row_counter <= a_row_counter + `SRAM_DATA_WIDTH'h1;
  2'b10 : a_row_counter <= a_row_counter;
  default: a_row_counter <= a_row_counter;
  endcase
  end

end

// DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) U1 (
//   .a(2'b01),
//   .b(2'b10),
//   .c(2'b10),
//   .rnd(3'b000),
//   .z(z_inst),
//   .status(status_inst)
// );
DW_fp_mac_inst
  FP_MAC (
  .inst_a(tb__dut__sram_input_read_data),
  .inst_b(tb__dut__sram_weight_read_data),
  .inst_c(accum),
  .inst_rnd(3'b0),
  .z_inst(z_fp_mac)
  // .status_inst(status_inst)
  );

endmodule

module DW_fp_mac_inst #(
  parameter inst_sig_width = 23,
  parameter inst_exp_width = 8,
  parameter inst_ieee_compliance = 0
) ( 
  input wire [inst_sig_width+inst_exp_width : 0] inst_a,
  input wire [inst_sig_width+inst_exp_width : 0] inst_b,
  input wire [inst_sig_width+inst_exp_width : 0] inst_c,
  input wire [2 : 0] inst_rnd,
  output wire [inst_sig_width+inst_exp_width : 0] z_inst,
  output wire [7 : 0] status_inst
);

  // Instance of DW_fp_mac
  DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) U1 (
    .a(inst_a),
    .b(inst_b),
    .c(inst_c),
    .rnd(inst_rnd),
    .z(z_inst),
    .status(status_inst) 
  );

endmodule: DW_fp_mac_inst

