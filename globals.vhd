library ieee;
use ieee.std_logic_1164.all;

package globals is
  -- all events the scancode decoder can send
  -- KEY_NONE is our own, it means no key or a key we don't use
  type key_event_type is (KEY_NONE, KEY_NUM, KEY_ADD, KEY_SUB, KEY_MUL, KEY_DIV, KEY_ENTER, KEY_RESET);

  -- the operations of the calculator
  type operator_type is (ADD, SUB, MUL, DIV);

end globals;




