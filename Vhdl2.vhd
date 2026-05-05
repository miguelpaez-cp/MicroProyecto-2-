library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity divisor_frecuencia is
    port(
        reloj_entrada : in  std_logic; -- PIN_G21 (50 MHz)
        reloj_salida  : out std_logic; -- Onda cuadrada (opcional, para un LED)
        tick_1s       : out std_logic  -- Pulso de un ciclo de reloj cada segundo
    );

end entity;


architecture rtl of divisor_frecuencia is		

    constant MAX_COUNT: unsigned(25 downto 0) := to_unsigned(49999999, 26);

    signal contador: unsigned(25 downto 0) := (others => '0');

    signal r_salida: std_logic := '0';



begin
    process(reloj_entrada)
    begin
        if rising_edge(reloj_entrada) then
            tick_1s <= '0'; 
            if contador = MAX_COUNT then
                contador <= (others => '0');
                r_salida <= not r_salida; -- Invierte la señal (genera 0.5 Hz)
                tick_1s  <= '1';          -- Dispara el pulso de sincronía
            else
                contador <= contador + 1;
            end if;
        end if;
    end process;
    reloj_salida <= r_salida;

end architecture rtl;