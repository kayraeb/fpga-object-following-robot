library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity object_following_top is
    port (
        CLOCK   : in  std_logic;
        LED     : out std_logic_vector(7 downto 0);
        TRIG    : out std_logic;
        ECHO    : in  std_logic;
        servo   : out std_logic;
        lmotors : out std_logic;
        rmotors : out std_logic
    );
end entity object_following_top;

architecture rtl of object_following_top is
    -- HC-SR04 round-trip pulse widths used by the original implementation.
    -- Approximately 58.2 us corresponds to 1 cm, so each step is about 5 cm.
    constant THRESHOLD_05_CM_US : natural := 291;
    constant THRESHOLD_10_CM_US : natural := 581;
    constant THRESHOLD_15_CM_US : natural := 871;
    constant THRESHOLD_20_CM_US : natural := 1161;
    constant THRESHOLD_25_CM_US : natural := 1451;
    constant THRESHOLD_30_CM_US : natural := 1741;
    constant THRESHOLD_35_CM_US : natural := 2031;
    constant THRESHOLD_40_CM_US : natural := 2321;

    signal echo_time_us      : unsigned(15 downto 0) := (others => '0');
    signal measurement_valid : std_logic := '0';
    signal object_detected   : std_logic := '0';
    signal led_reg           : std_logic_vector(7 downto 0) := (others => '0');
begin
    ultrasonic_sensor : entity work.ultrasonic_controller
        generic map (
            CLOCK_HZ            => 100_000_000,
            TRIGGER_INTERVAL_US => 250_000,
            TRIGGER_PULSE_US    => 10,
            MAX_ECHO_US         => 30_000
        )
        port map (
            clk               => CLOCK,
            echo_async        => ECHO,
            trigger           => TRIG,
            echo_time_us      => echo_time_us,
            measurement_valid => measurement_valid
        );

    servo_driver : entity work.servo_controller
        generic map (
            CLOCK_HZ        => 100_000_000,
            PERIOD_US       => 20_000,
            ACTIVE_PULSE_US => 1_000
        )
        port map (
            clk          => CLOCK,
            enable       => object_detected,
            servo_output => servo
        );

    wheel_driver : entity work.motor_controller
        port map (
            object_detected => object_detected,
            left_motors     => lmotors,
            right_motors    => rmotors
        );

    -- Update the bar graph and motion mode only when a complete measurement
    -- arrives. This avoids reacting to partial ECHO pulses.
    process (CLOCK)
        variable pulse_width_us : natural;
    begin
        if rising_edge(CLOCK) then
            if measurement_valid = '1' then
                pulse_width_us := to_integer(echo_time_us);

                if pulse_width_us < THRESHOLD_05_CM_US then
                    led_reg <= "11111111";
                    object_detected <= '1';
                elsif pulse_width_us < THRESHOLD_10_CM_US then
                    led_reg <= "11111110";
                    object_detected <= '1';
                elsif pulse_width_us < THRESHOLD_15_CM_US then
                    led_reg <= "11111100";
                    object_detected <= '1';
                elsif pulse_width_us < THRESHOLD_20_CM_US then
                    led_reg <= "11111000";
                    object_detected <= '1';
                elsif pulse_width_us < THRESHOLD_25_CM_US then
                    led_reg <= "11110000";
                    object_detected <= '1';
                elsif pulse_width_us < THRESHOLD_30_CM_US then
                    led_reg <= "11100000";
                    object_detected <= '1';
                elsif pulse_width_us < THRESHOLD_35_CM_US then
                    led_reg <= "11000000";
                    object_detected <= '1';
                elsif pulse_width_us < THRESHOLD_40_CM_US then
                    led_reg <= "10000000";
                    object_detected <= '1';
                else
                    led_reg <= "00000000";
                    object_detected <= '0';
                end if;
            end if;
        end if;
    end process;

    LED <= led_reg;
end architecture rtl;
