//! 
//! 
//! ¬ соответствие со стандартом на AXI-Stream ширина шины tdata должна быть кратна 8.

module coder_axis_native #(
    parameter integer CODER_WIDTH_in = 4,                                        //! разр€дность
    parameter integer CODER_WIDTH_out = 4,                                        //! разр€дность 
    parameter integer IN_AXIS_WIDTH  = $ceil($itor(CODER_WIDTH_in) / 8) * 8,     //! разр€дность шины tdata 
    parameter integer OUT_AXIS_WIDTH  = $ceil($itor(CODER_WIDTH_out) / 8) * 8   //! разр€дность шины tdata

//    parameter integer IN_AXIS_WIDTH  = 32,     //! разр€дность шины tdata 
//    parameter integer OUT_AXIS_WIDTH  = 20   //! разр€дность шины tdata 
) (
    input                           aclk,            //! тактовый сигнал
    input                           aresetn,         //! асинхронный сброс. активный уровень - 0
    //! @virtualbus data1_i @dir in
    input       [IN_AXIS_WIDTH-1:0] data1_i_tdata,   //! входные данные
    input                           data1_i_tvalid,  //! сигнал валидности данных
    output                          data1_i_tready,  //! сигнал готовности прин€ть данные @end
    //! @virtualbus data2_i @dir in
//    input       [IN_AXIS_WIDTH-1:0] data2_i_tdata,   //! входные данные
//    input                           data2_i_tvalid,  //! сигнал валидности данных
//    output                          data2_i_tready,  //! сигнал готовности прин€ть данные @end
    //! @virtualbus data_o @dir out
    output reg [OUT_AXIS_WIDTH-1:0] data_o_tdata,    //! выходные данные
    output                          data_o_tvalid,   //! сигнал валидности данных
    input                           data_o_tready    //! сигнал готовности прин€ть данные @end
);

  reg  [CODER_WIDTH_in-1:0] coder_in_1;  //! первый вход комбинационного кодера 
//  reg  [CODER_WIDTH-1:0] adder_in_2;  //! второй вход комбинационного сумматора
  wire [  CODER_WIDTH_out-1:0] coder_out;   //! выход комбинационного кодера

  wire data1_i_ce; //! сигнал загрузки во входной регистр 
//  wire data2_i_ce; //! сигнал загрузки во входной регистр второго слагаемого
  wire data_o_ce;  //! сигнал загрузки в выходной регистр результата 
  
  //! входной регистр 
  always @(posedge aclk or negedge aresetn) begin : data1_i_reg
    if (!aresetn) coder_in_1 <= '0;
    else if (data1_i_ce) coder_in_1 <= data1_i_tdata;
  end

  //! входной регистр второго слагаемого
//  always @(posedge aclk or negedge aresetn) begin : data2_i_reg
//    if (!aresetn) adder_in_2 <= '0;
//    else if (data2_i_ce) adder_in_2 <= data2_i_tdata;
//  end

  //! комбинационный 
  coder_comb #(
      .WIDTH_in(CODER_WIDTH_in),
      .WIDTH_out(CODER_WIDTH_out)
  ) coder_comb (
      .data1_i(coder_in_1),
//      .data2_i(adder_in_2),
      .data_o (coder_out)
  );

  //! выходной регистр результата 
  always @(posedge aclk or negedge aresetn) begin : data_o_reg
    if (!aresetn) data_o_tdata <= '0;
    else if (data_o_ce) data_o_tdata <= coder_out; // 20'hAAAAA; // coder_out;
  end
  
  //! блок управлени€ загрузкой регистров и сигналами AXI-Stream интерфейса
  coder_axis_cu coder_axis_cu (
      .aclk(aclk),
      .aresetn(aresetn),
      .data1_i_ce(data1_i_ce),
//      .data2_i_ce(data2_i_ce),
      .data_o_ce(data_o_ce),
      .data1_i_tready(data1_i_tready),
      .data1_i_tvalid(data1_i_tvalid),
//      .data2_i_tready(data2_i_tready),
//      .data2_i_tvalid(data2_i_tvalid),
      .data_o_tready(data_o_tready),
      .data_o_tvalid(data_o_tvalid)
  );

endmodule

