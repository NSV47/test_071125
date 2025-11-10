
//! Простой комбинационный параметризируемый беззнаковый кодер.
//! 

//! { signal: [
//!  { name: "data1_i", wave: "====", data: ["4", "9",  "13", "5"] },
//!  { name: "data2_i", wave: "====", data: ["1", "3",  "13", "2"] },
//!  { name: "data_o",  wave: "====", data: ["5", "12", "26", "7"] }
//! ],
//!  head:{
//!     text:'Временные диаграммы работы'
//!  },
//!  config: {
//!    hscale: 3
//!  }
//!}

module coder_comb #(
    parameter integer WIDTH_in = 32,     //! разрядность слагаемых
    parameter integer WIDTH_out = 20     //! разрядность слагаемых
) (
    input  [WIDTH_in-1:0] data1_i,     //! первое слагаемое
//    input  [WIDTH-1:0] data2_i,     //! второе слагаемое
    output [  WIDTH_out-1:0] data_o       //! результат сложения
);

  //! непрерывное присваивание, реализующее суммирование
//  assign data_o = data1_i + data2_i;
//    assign data_o = data1_i;
    assign data_o = {data1_i[3:2],2'b00};
//    assign data_o = {data1_i[31:24], data1_i[15:13], data1_i[23:16], data1_i[7:5]};
//    assign data_o = 24'hAAAAAA;

endmodule