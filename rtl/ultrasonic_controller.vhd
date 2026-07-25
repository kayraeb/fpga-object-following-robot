library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Drives an HC-SR04-compatible ultrasonic sensor and measures the ECHO pulse
-- width in microseconds. The asynchronous ECHO input is synchronized before
-- edge detection, and all sequential logic stays in the system-clock domain.
entity ultrasonic_controller is
    generic (
        CLOCK_HZ            : positive := 100_000_000;
        TRIGGER_INTERVAL_US : positive := 250_000;
        TRIGGER_PULSE_US    : positive := 10;
        MAX_ECHO_US         : positive := 30_000
    );
    port (
        clk               : in  std_logic;
        echo_async        : in  std_logic;
        trigger           : out std_logic;
        echo_time_us      : out unsigned(15 downto 0);
        measurement_valid : out std_logic
    );
end entity ultrasonic_controller;

architecture rtl of ultrasonic_controller is
    constant CYCLES_PER_US : positive := CLOCK_HZ / 1_000_000;

    signal us_divider          : integer range 0 to CYCLES_PER_US - 1 := 0;
    signal interval_counter_us : integer range 0 to TRIGGER_INTERVAL_US - 1 := 0;
    signal echo_counter_us     : integer range 0 to MAX_ECHO_US := 0;

    signal echo_meta           : std_logic := '0';
    signal echo_sync           : std_logic := '0';
    signal echo_sync_delayed   : std_logic := '0';

    signal trigger_reg         : std_logic := '1';
    signal echo_time_reg       : unsigned(15 downto 0) := (others => '0');
    signal measurement_valid_reg : std_logic := '0';
begin
    assert CLOCK_HZ mod 1_000_000 = 0
        report "CLOCK_HZ must be an integer multiple of 1 MHz"
        severity failure;

    assert MAX_ECHO_US <= 65_535
        report "MAX_ECHO_US must fit in echo_time_us"
        severity failure;

    process (clk)
        variable microsecond_tick : boolean;
    begin
        if rising_edge(clk) then
            -- Two-flip-flop synchronizer for the sensor's asynchronous ECHO pin.
            echo_meta         <= echo_async;
            echo_sync         <= echo_meta;
            echo_sync_delayed <= echo_sync;

            measurement_valid_reg <= '0';
            microsecond_tick := false;

            if us_divider = CYCLES_PER_US - 1 then
                us_divider <= 0;
                microsecond_tick := true;
            else
                us_divider <= us_divider + 1;
            end if;

            if microsecond_tick then
                -- Emit a 10 us trigger pulse once per measurement interval.
                if interval_counter_us < TRIGGER_PULSE_US then
                    trigger_reg <= '1';
                else
                    trigger_reg <= '0';
                end if;

                if interval_counter_us = TRIGGER_INTERVAL_US - 1 then
                    interval_counter_us <= 0;
                else
                    interval_counter_us <= interval_counter_us + 1;
                end if;

                -- Measure ECHO high time, saturating at MAX_ECHO_US.
                if echo_sync = '1' and echo_counter_us < MAX_ECHO_US then
                    echo_counter_us <= echo_counter_us + 1;
                end if;
            end if;

            -- Start a fresh measurement on the synchronized rising edge.
            if echo_sync = '1' and echo_sync_delayed = '0' then
                echo_counter_us <= 0;
            end if;

            -- Latch the completed pulse width on the synchronized falling edge.
            if echo_sync = '0' and echo_sync_delayed = '1' then
                echo_time_reg <= to_unsigned(echo_counter_us, echo_time_reg'length);
                measurement_valid_reg <= '1';
            end if;
        end if;
    end process;

    trigger           <= trigger_reg;
    echo_time_us      <= echo_time_reg;
    measurement_valid <= measurement_valid_reg;
end architecture rtl;
