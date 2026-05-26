pageextension 50008 "QIX Customer Ledger Entries" extends "Customer Ledger Entries"
{
    // //CD  Added a new menu item on the Application button
    // 
    // AXJST00006 - Prepaid Bank Deposit
    //   09/01/04 - Add Reference No. to the form
    //            - Added External Document No. to the form
    // 
    // AXDS00037JST - See Document Date on Customer Card
    //   2005/10/05 - Added Document Date to the form
    layout
    {
        modify("Currency Code")
        {
            Visible = false;
        }
        addafter("Document No.")
        {
            field("QIX Document Date"; "Document Date")
            {
                ApplicationArea = All;
            }
        }
        addafter("Reason Code")
        {
            field("QIX Reference No."; "QIX Reference No.")
            {
                ApplicationArea = All;
            }
        }
    }
    actions
    {
        addafter("Apply Entries")
        {
            action("QIX Apply &Deposits")
            {
                Caption = 'Apply &Deposits';
                RunObject = Page "QIX Deposit to Apply Ledg Ent.";
                RunPageLink = "Customer No." = FIELD("Customer No."),
                              "Document Type" = CONST(Invoice);
                RunPageView = SORTING("Customer No.", Open)
                              WHERE(Open = CONST(true));
                ApplicationArea = All;
            }
        }
    }
}

