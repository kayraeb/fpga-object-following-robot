library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_ultrasonic_controller is
end entity tb_ultrasonic_controller;

architecture test of tb_ultrasonic_controller is
    constant CLOCK_HZ     : positive := 1_000_000;
    constant CLOCK_PERIOD : time := 1 sec / CLOCK_HZ;

    signal clk               : std_logic := '0';
    signal echo_async        : std_logic := '0';
    signal trigger           : std_logic;
    signal echo_time_us      : unsigned(15 downto 0);
    signal measurement_valid : std_logic;
begin
    clk <= not clk after CLOCK_PERIOD / 2;

    dut : entity work.ultrasonic_controller
        generic map (
            CLOCK_HZ            => CLOCK_HZ,
            TRIGGER_INTERVAL_US => 100,
            TRIGGER_PULSE_US    => 10,
            MAX_ECHO_US         => 80
        )
        port map (
            clk               => clk,
            echo_async        => echo_async,
            trigger           => trigger,
            echo_time_us      => echo_time_us,
            measurement_valid => measurement_valid
        );

    stimulus : process
    begin
        -- Verify the configured trigger pulse width.
        wait until trigger = '0';
        assert now >= 9 us and now <= 13 us
            report "Trigger pulse width is outside the expected range"
            severity error;

        -- Emulate an approximately 30 us ECHO pulse.
        wait for 10 us;
        echo_async <= '1';
        wait for 30 us;
        echo_async <= '0';

        wait until measurement_valid = '1';
        assert to_integer(echo_time_us) >= 28 and to_integer(echo_time_us) <= 32
            report "Measured ECHO width is outside the expected range"
            severity error;

        report "ultrasonic_controller test passed" severity note;
        stop;
        wait;
    end process;
end architecture test;
