library ieee;
use ieee.std_logic_1164.all;

-- Generates a standard 50 Hz servo control signal while enabled.
-- The original project used a 1 ms pulse to actuate the decorative mechanism.
-- When disabled, the output is held low to preserve the observed project behavior.
entity servo_controller is
    generic (
        CLOCK_HZ       : positive := 100_000_000;
        PERIOD_US      : positive := 20_000;
        ACTIVE_PULSE_US: positive := 1_000
    );
    port (
        clk          : in  std_logic;
        enable       : in  std_logic;
        servo_output : out std_logic
    );
end entity servo_controller;

architecture rtl of servo_controller is
    constant CYCLES_PER_US : positive := CLOCK_HZ / 1_000_000;
    constant PERIOD_CYCLES : positive := PERIOD_US * CYCLES_PER_US;
    constant PULSE_CYCLES  : positive := ACTIVE_PULSE_US * CYCLES_PER_US;

    signal period_counter : integer range 0 to PERIOD_CYCLES - 1 := 0;
    signal servo_reg      : std_logic := '0';
begin
    assert CLOCK_HZ mod 1_000_000 = 0
        report "CLOCK_HZ must be an integer multiple of 1 MHz"
        severity failure;

    assert ACTIVE_PULSE_US < PERIOD_US
        report "ACTIVE_PULSE_US must be shorter than PERIOD_US"
        severity failure;

    process (clk)
    begin
        if rising_edge(clk) then
            if enable = '0' then
                period_counter <= 0;
                servo_reg <= '0';
            else
                if period_counter = PERIOD_CYCLES - 1 then
                    period_counter <= 0;
                else
                    period_counter <= period_counter + 1;
                end if;

                if period_counter < PULSE_CYCLES then
                    servo_reg <= '1';
                else
                    servo_reg <= '0';
                end if;
            end if;
        end if;
    end process;

    servo_output <= servo_reg;
end architecture rtl;
