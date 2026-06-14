// Verification agent package — transaction types

package agent_pkg;

    typedef struct packed {
        logic [31:0] addr;
        logic [31:0] data;
    } fac_txn_t;

    typedef struct packed {
        logic [31:0] addr;
        logic [63:0] data;
    } wifi_txn_t;

    typedef struct packed {
        logic [31:0] addr;
        logic [95:0] data;
    } bt_txn_t;

    typedef struct packed {
        logic [31:0] addr;
        logic [31:0] data;
    } read_txn_t;

endpackage
