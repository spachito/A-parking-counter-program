library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_parking_counter is
end entity;

architecture tb of tb_parking_counter is

    signal clk       : std_logic := '0';
    signal we        : std_logic := '0';
    signal din       : std_logic_vector(3 downto 0) := (others => '0');
    signal A         : std_logic_vector(1 downto 0) := "00";
    signal B         : std_logic_vector(1 downto 0) := "00";
    signal PARKFREE  : std_logic_vector(3 downto 0);
    signal EMPTY     : std_logic;
    signal FULL      : std_logic;

    constant period : time := 10 ns;

begin

    -- Clock generation
    clk <= not clk after period/2;

    -- DUT
    dut : entity work.parking_counter_top
        port map (
            clk      => clk,
            we       => we,
            din      => din,
            A        => A,
            B        => B,
            PARKFREE => PARKFREE,
            EMPTY    => EMPTY,
            FULL     => FULL
        );

    -- Stimulus
    stim_proc : process
    begin
        ------------------------------------------------------------------
        -- Load PARKTOTAL = 5
        ------------------------------------------------------------------
        din <= "0101";
        we  <= '1';
        wait for period;
        we  <= '0';
        wait for period;

        assert PARKFREE = "0101"
        report "Initial PARKFREE not equal to PARKTOTAL"
        severity error;

        ------------------------------------------------------------------
        -- Car enters from gate A
        ------------------------------------------------------------------
        A <= "10"; wait for period;
        A <= "11"; wait for period;
        A <= "01"; wait for period;
        A <= "00"; wait for period;

        wait for period;

        assert PARKFREE = "0100"
        report "Car entry from A failed"
        severity error;

        ------------------------------------------------------------------
        -- Car exits from gate B
        ------------------------------------------------------------------
        B <= "01"; wait for period;
        B <= "11"; wait for period;
        B <= "10"; wait for period;
        B <= "00"; wait for period;

        wait for period;

        assert PARKFREE = "0101"
        report "Car exit from B failed"
        severity error;

        ------------------------------------------------------------------
        -- Fill parking completely
        ------------------------------------------------------------------
        for i in 1 to 5 loop
            A <= "10"; wait for period;
            A <= "11"; wait for period;
            A <= "01"; wait for period;
            A <= "00"; wait for period;
            wait for period;
        end loop;

        assert FULL = '1'
        report "FULL not asserted when parking is full"
        severity error;

        ------------------------------------------------------------------
        -- Try illegal entry (should trigger assert in design)
        ------------------------------------------------------------------
        A <= "10"; wait for period;
        A <= "11"; wait for period;
        A <= "01"; wait for period;
        A <= "00"; wait for period;

        wait for period;

        ------------------------------------------------------------------
        -- End of simulation
        ------------------------------------------------------------------
        wait for 5*period;

        assert false
        report "End of simulation"
        severity failure;

    end process;

end architecture;
