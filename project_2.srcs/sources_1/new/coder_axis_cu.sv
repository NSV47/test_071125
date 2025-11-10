//! Конечный автомат управления служебными сигналами кодера 
//! с AXI-Stream интерфейсами. Модуль управляет загрузкой данных
//! во внутренние регистры кодера и формирует tvalid и tready
//! сигналы
module coder_axis_cu (
    input aclk,    //! тактовый сигнал
    input aresetn, //! асинхронный сброс. активный уровень - 0

    output data1_i_ce,  //! загрузка во внутренний регистр
//    output data2_i_ce,  //! загрузка во внутренний регистр
    output data_o_ce,   //! загрузка результата в выходной регистр

    input  data1_i_tvalid,  //! сигнал валидности данных
    output data1_i_tready,  //! сигнал готовности принять данные
    
//    input  data2_i_tvalid,  //! сигнал валидности данных
//    output data2_i_tready,  //! сигнал готовности принять данные

    output data_o_tvalid,  //! сигнал валидности данных
    input  data_o_tready   //! сигнал готовности принять данные
);

  localparam IDLE = 3'b000;               //! состояние сброса устройства
  localparam WAIT_INPUT_DATA = 3'b001;    //! состояние готовности получать данные
//  localparam WAIT_DATA1_INPUT = 3'b010;   //! состояние после получения второго слагаемого и ожидания первого    ???
//  localparam WAIT_DATA2_INPUT = 3'b011;   //! состояние после получения первого слагаемого и ожидания второго
  localparam LOAD_OUTPUT_DATA = 3'b100;   //! состояние после получения слагаемых и формирования суммы
  localparam WAIT_OUTPUT_READY = 3'b101;  //! состояние ожидания, когда следующий блок примет результат суммы

  //! состояние конечного автомата
  reg [2:0] state;
  
  //! логика перехода между состояниями автомата
  always @(posedge aclk or negedge aresetn) begin : FSM_State_Transition
    if (!aresetn) state <= IDLE;
    else
      case (state)
        // после снятия сигнала сброса ожидаем входные данные
        IDLE:
          state <= WAIT_INPUT_DATA;

        // в каждом такте можем получить первое слагаемое,               ???
        // второе слагаемое или сразу оба. от этого зависит следующее    ???
        // состояние. наличие входных данных определяется по
        // сигналу tvalid
        WAIT_INPUT_DATA:
          if (data1_i_tvalid) state <= LOAD_OUTPUT_DATA; // if (data1_i_tvalid && data2_i_tvalid) state <= LOAD_OUTPUT_DATA;
//          else if (data1_i_tvalid) state <= WAIT_DATA2_INPUT;
//          else if (data2_i_tvalid) state <= WAIT_DATA1_INPUT;
          
        // второе слагаемое получили, ждем первое слагаемое
//        WAIT_DATA1_INPUT:
//          if (data1_i_tvalid) state <= LOAD_OUTPUT_DATA;

        // первое слагаемое получили, ждем второе слагаемое
//        WAIT_DATA2_INPUT:
//          if (data2_i_tvalid) state <= LOAD_OUTPUT_DATA;

        // получили данные. обрабатываем и загружаем
        // результат в выходной регистр
        LOAD_OUTPUT_DATA:
          state <= WAIT_OUTPUT_READY;

        // ожидаем готовность приемника получить результат обработки
        WAIT_OUTPUT_READY:
          if (data_o_tready) state <= WAIT_INPUT_DATA;
          
        default:
          state <= WAIT_INPUT_DATA;

      endcase
  end
  
  // пока не получено первое слагаемое его можно получить по AXI-Stream
  // и загрузить во входной внутренний регистр сумматора
  assign data1_i_ce = (state == WAIT_INPUT_DATA); // assign data1_i_ce = (state == WAIT_INPUT_DATA) || (state == WAIT_DATA1_INPUT);
  assign data1_i_tready = data1_i_ce;

  // пока не получено второе слагаемое его можно получить по AXI-Stream
  // и загрузить во входной внутренний регистр сумматора
//  assign data2_i_ce = (state == WAIT_INPUT_DATA) || (state == WAIT_DATA2_INPUT);
//  assign data2_i_tready = data2_i_ce;

  // загружаем результат суммы, после получения обоих слагаемых
  assign data_o_ce = (state == LOAD_OUTPUT_DATA);

  // после загрузки суммы в выходной регистр устанавливаем сигнал валидности
  assign data_o_tvalid = (state == WAIT_OUTPUT_READY);

endmodule