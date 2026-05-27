with Interfaces; use Interfaces;
with System;
with Ada.Real_Time; use Ada.Real_Time;
package body Sound is

   RCC_AHB1ENR : Unsigned_32 with Address => System'To_Address (16#40023830#);
   GPIOA_MODER : Unsigned_32 with Address => System'To_Address (16#40020000#);
   GPIOA_ODR   : Unsigned_32 with Address => System'To_Address (16#40020014#);

   RCC_APB1ENR  : Unsigned_32 with Address => System'To_Address (16#40023840#);
   GPIOA_AFRL   : Unsigned_32 with Address => System'To_Address (16#40020020#);
   USART2_SR    : Unsigned_32 with Address => System'To_Address (16#40004400#);
   USART2_DR    : Unsigned_32 with Address => System'To_Address (16#40004404#);
   USART2_BRR   : Unsigned_32 with Address => System'To_Address (16#40004408#);
   USART2_CR1   : Unsigned_32 with Address => System'To_Address (16#4000440C#);

   procedure Init_UART is
   begin
      RCC_APB1ENR := RCC_APB1ENR or Shift_Left (1, 17);
      GPIOA_MODER := (GPIOA_MODER and not Shift_Left (3, 4)) or Shift_Left (2, 4);
      GPIOA_MODER := (GPIOA_MODER and not Shift_Left (3, 6)) or Shift_Left (2, 6);
      GPIOA_AFRL := (GPIOA_AFRL and not Shift_Left (16#F#, 8)) or Shift_Left (7, 8);
      GPIOA_AFRL := (GPIOA_AFRL and not Shift_Left (16#F#, 12)) or Shift_Left (7, 12);
      USART2_BRR := 48_000_000 / 115200;
      USART2_CR1 := Shift_Left (1, 13) or Shift_Left (1, 3) or Shift_Left (1, 2);
   end Init_UART;

   procedure UART_Send_Char (C : Character) is
   begin
      while (USART2_SR and Shift_Left (1, 7)) = 0 loop
         null;
      end loop;
      USART2_DR := Character'Pos (C);
   end UART_Send_Char;

   procedure UART_Send_String (S : String) is
   begin
      for I in S'Range loop
         UART_Send_Char (S (I));
      end loop;
   end UART_Send_String;

   procedure Initialize_Sound is
   begin
      RCC_AHB1ENR := RCC_AHB1ENR or 1;
      GPIOA_MODER := (GPIOA_MODER and not 3) or 1;
      Init_UART;
      UART_Send_String ("Sound system ready" & ASCII.CR & ASCII.LF);
   end Initialize_Sound;

   procedure Play_Tone (Frequency : Positive; Duration_Ms : Natural) is
      Period_us       : constant Positive := 1_000_000 / Frequency;
      Half_period_us  : constant Positive := Period_us / 2;
      Total_Periods   : constant Natural := (Duration_Ms * 1000) / Period_us;
      Next_Time       : Time;
   begin
      UART_Send_String ("Playing tone: ");
      UART_Send_String (Positive'Image (Frequency) & " Hz, ");
      UART_Send_String (Natural'Image (Duration_Ms) & " ms, ");
      UART_Send_String (Natural'Image (Total_Periods) & " periods" & ASCII.CR & ASCII.LF);

      Next_Time := Clock;
      for Elapsed in 1 .. Total_Periods loop
         GPIOA_ODR := GPIOA_ODR xor 1;
         Next_Time := Next_Time + Microseconds (Half_period_us);
         delay until Next_Time;
      end loop;
      GPIOA_ODR := GPIOA_ODR and not 1;
   end Play_Tone;

   procedure Stop_Sound is
   begin
      GPIOA_ODR := GPIOA_ODR and not 1;
      UART_Send_String ("Sound stopped" & ASCII.CR & ASCII.LF);
   end Stop_Sound;

   procedure Play_Melody is
      type Note is record
         Freq : Positive;
         Dur  : Natural;
      end record;
      Melody : constant array (1..8) of Note := (
         (440, 200), (494, 200), (523, 200), (587, 200),
         (523, 200), (494, 200), (440, 200), (392, 400));
      Pause_Time : constant Time_Span := Milliseconds (50);
      Next_Time  : Time;
   begin
      UART_Send_String ("Starting melody" & ASCII.CR & ASCII.LF);
      Next_Time := Clock;
      for N of Melody loop
         Play_Tone (N.Freq, N.Dur);
         Next_Time := Next_Time + Pause_Time;
         delay until Next_Time;
      end loop;
      UART_Send_String ("Melody finished" & ASCII.CR & ASCII.LF);
   end Play_Melody;

end Sound;
