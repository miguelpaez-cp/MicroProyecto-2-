library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity testtbench is
end entity;

architecture sim of testtbench is
    -- Señales de interfaz
    signal clk_tb  : std_logic := '0';
    signal key_tb  : std_logic_vector(1 downto 0) := "11";
    signal sw_tb   : std_logic_vector(3 downto 0) := "0000";
    signal hex0_tb, hex1_tb, hex2_tb : std_logic_vector(6 downto 0);

    constant period : time := 20 ns;

begin
    -- Instanciación del TOP
    uut: entity work.fms
        port map (
            CLOCK_50 => clk_tb,
            KEY      => key_tb,
            SW       => sw_tb,
            HEX0     => hex0_tb,
            HEX1     => hex1_tb,
            HEX2     => hex2_tb
        );

    -- Generador de Reloj
    clk_tb <= not clk_tb after period / 2;

    -- Proceso de estímulos
    stim_proc: process
    begin
        -- Reset inicial (Validación D)
        key_tb(0) <= '0'; wait for 100 ns;
        key_tb(0) <= '1'; wait for 100 ns;

        -- Inicio de copia (Validación B)
        key_tb(1) <= '0'; wait for 200 ns;
        key_tb(1) <= '1';

        wait for 40 us; -- Tiempo de copia

        -- Lectura manual (Validación A y C)
        sw_tb <= "0010"; wait for 10 us;
        sw_tb <= "0101"; wait for 10 us;
        wait;
    end process;
end architecture;