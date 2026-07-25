library ieee;
use ieee.std_logic_1164.all;

-- Selects between the two motion modes used by the original robot:
--   0: search by driving only the left-side motor channel
--   1: follow by driving both motor channels forward
entity motor_controller is
    port (
        object_detected : in  std_logic;
        left_motors     : out std_logic;
        right_motors    : out std_logic
    );
end entity motor_controller;

architecture rtl of motor_controller is
begin
    left_motors  <= '1';
    right_motors <= object_detected;
end architecture rtl;
