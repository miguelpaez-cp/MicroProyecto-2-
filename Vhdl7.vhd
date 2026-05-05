library ieee;
use ieee.std_logic_1164.all;

package pkg_proyecto is
    component seg7 is
        port(
            bin : in  std_logic_vector(3 downto 0);
            seg : out std_logic_vector(6 downto 0)
        );
    end component;

    component divisor_frecuencia is
        port (
            reloj_entrada : in  std_logic;
            reloj_salida  : out std_logic;
            tick_1s       : out std_logic
        );
    end component;

    component rom_sync is
        port (
            clk      : in  std_logic;
            addr     : in  std_logic_vector(3 downto 0);
            data_out : out std_logic_vector(7 downto 0)
        );
    end component;

    component ram_sincrona is
        port (
            clk      : in  std_logic;
            rd_en    : in  std_logic;
            wr_en    : in  std_logic;
            addr     : in  std_logic_vector(3 downto 0);
            data_in  : in  std_logic_vector(7 downto 0);
            data_out : out std_logic_vector(7 downto 0)
        );
    end component;
end package;