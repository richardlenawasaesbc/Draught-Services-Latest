pageextension 50002 "QIX BankAccountLedgerEntries" extends "Bank Account Ledger Entries"
{
    // QIX01.036 Modify Bank Account Ledger Entry
    //   01.12
    //     20151218CST: add field: "Source Document No."
    layout
    {
        addafter(Open)
        {
            field("QIX Source Document No."; "QIX Source Document No.")
            {
                ApplicationArea = All;
            }
        }
    }
}

