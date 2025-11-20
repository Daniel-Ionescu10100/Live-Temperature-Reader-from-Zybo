library ieee; --includerea librariilor esentiale modulului nostru
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;
-- Declararea entității pentru impartirea cu refacerea restului partial
entity RestoringDivision is
 generic ( N : integer := 12); -- Dimensiunea de referinta a vectorilor de intrare/ieșire
 port (
 clk : in std_logic; -- Semnalul de ceas
 rst : in std_logic; -- Semnalul de reset
 start : in std_logic; -- Semnalul de start pentru inițierea diviziunii
 dividend : in std_logic_vector(N-1 downto 0); -- Dividendul (numaratorul)
 divisor : in std_logic_vector(N-1 downto 0); -- Divisorul (numitorul)
 quotient : out std_logic_vector(N-1 downto 0); -- Ieșirea pentru cât
 remainder : out std_logic_vector(N downto 0); -- Ieșirea pentru rest
 gata : out std_logic -- Semnal care va indica ca operatia e finalizata
 );
end entity RestoringDivision;
architecture Behavioral of RestoringDivision is
-- Definirea tipului de stare pentru FSM, FSM-ul nostrum are 3 stari
 type state_type is (S_ASTEPTARE, S_CALCUL, S_FINAL);
 signal state : state_type; -- semnal pentru stocarea starii curente
 signal A : std_logic_vector(N downto 0); -- semnalul unde vom stoca restul partial
 signal M : std_logic_vector(N downto 0); -- semnal unde stocam divizorul nostru
 signal Q : std_logic_vector(N-1 downto 0); -- Q e catul pe N biți
 signal contor : integer range 0 to N; -- contor pentru numărul de iterații
begin
 process(clk, rst)
 variable A_prim, A_partial : std_logic_vector(N downto 0); -- Variabile pentru A
 variable Q_partial : std_logic_vector(N-1 downto 0);
 variable currentCont : integer range 0 to N;
 begin
 if rst = '1' then -- reseteaza tot
 state <= S_ASTEPTARE;
 M <= (others => '0');
 Q <= (others => '0');
 gata <= '0';
 contor <= N;
 elsif rising_edge(clk) then
 case state is --itereaza prin starile FSM-ului pentu a rezolva impartirea
 when S_ASTEPTARE =>
 if start = '1' then
 -- incarca divizorul in M si extinde-l la N+1 biti.
 M <= (not('0' & divisor)) + 1; --Transformam M in -M folosind complement fata de 2
 Q <= dividend; --incarcam dividentul
 A <= (others => '0'); -- Initializam A la 0
 contor <= N; -- Initializam contorul la numarul de biti ai operanzilor
 state <= S_CALCUL;
 end if;
 when S_CALCUL =>
 currentCont := contor;
 Q_partial := Q;
 -- Deplasare A la stanga si concatenare cu MSB a lui Q
 A_prim := A(N-1 downto 0) & Q_partial(N-1);
 Q_partial(N-1 downto 1) := Q_partial(N-2 downto 0); -- Shift left Q
 -- Salvam valuarea lui A inainte de procesare in caz ca vrem sa-l restauram
 A_partial := A_prim;
 -- Realizam operatia A = A - M, care in complement fata de 2 e A = A + M
 A_prim := A_prim + M;
 if A_prim(N) = '1' then --verificam MSB a lui A daca este 1
 A_prim := A_partial; -- In cazul in care este MSB a lui A e 1 restauram restul nostru
 Q_partial(0) := '0'; -- si setam LSB a lui Q la 0
 else -- altfel
 Q_partial(0) := '1'; -- si setam LSB a lui Q la 1
 end if;
 -- decrementeaza contorul
 currentCont := currentCont - 1;
 -- Actualizarea semnalelor interne
 A <= A_prim; -- Actualizarea lui A
 Q <= Q_partial; -- Actualizarea lui Q
 contor <= currentCont; -- Actualizarea contorului
 -- Verificarea dacă calculul este complet
 if currentCont = 0 then
 state <= S_FINAL; -- Schimbarea stării la finalizare
 end if;
 when S_FINAL =>
 -- Ieșirea pentru cât și rest. Stocam
 quotient <= Q; --iesirea pentru cat
 remainder <= A; --iesirea pentru rest
 gata <= '1'; --semnalul 1 pentru gata care indica ca e finalizata operatia
 state <= S_ASTEPTARE; -- Revenirea la starea de așteptare
 end case;
 end if;
 end process;
 end architecture Behavioral;