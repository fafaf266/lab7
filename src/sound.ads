package Sound is
   procedure Initialize_Sound;
   procedure Play_Tone (Frequency : Positive; Duration_Ms : Natural);
   procedure Stop_Sound;
   procedure Play_Melody;
end Sound;
