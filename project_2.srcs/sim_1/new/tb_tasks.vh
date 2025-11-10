`ifndef TB_TASKS_VH
`define TB_TASKS_VH

`include "tb_defines.vh"

// эталонный сумматор
task gold_coder(input integer unsigned data1_i, output integer unsigned data_o); // , input integer data2_i
  integer unsigned gold, in_1; // , in_2
  begin
    in_1 = data1_i[`WIDTH-1:0];
//    in_2 = data2_i[`WIDTH-1:0];
//    data_o = in_1 + in_2;
//    data_o = in_1;
    data_o = {data1_i[1:0], data1_i[3:2]};
//    data_o = {data1_i[31:24], data1_i[15:14], 12'b0, data1_i[23:16], data1_i[7:6]};
  end
endtask

// сравнение с эталонной моделью
task compare(input integer unsigned data1_i, input integer unsigned data_o, inout reg error_flag); // , input integer data2_i
  integer unsigned gold_out, dut_out;
  begin
    gold_coder(data1_i, gold_out); // , data2_i
    dut_out = data_o[`WIDTH-1:0];
    // вывод на экран и установка флага ошибки
    if (gold_out != dut_out) begin
      $display("ERROR! Data mismatch! input 1: %0b, output: %0b, gold: %0b, time: %0t", data1_i, dut_out, gold_out, $time); // , input 2: %0d , data2_i
      error_flag = 1'b1;
    end
  end
endtask

// проверка число обработанных сложений и завершение теста
task check_finish(input integer unsigned trans_cnt, input integer unsigned trans_number, input reg error_flag);
  begin
    if (trans_cnt == trans_number) begin
      if (error_flag) begin
        $display("----------------------");
        $display("---- TEST FAILED! ----");
        $display("----------------------");
      end else begin
        $display("----------------------");
        $display("---- TEST PASSED! ----");
        $display("----------------------");
      end
      $finish;
    end
  end
endtask

`endif