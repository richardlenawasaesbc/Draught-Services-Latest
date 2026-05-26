pageextension 50009 "QIX Customer List" extends "Customer List"
{
    // //CD  Add Deposit Entries as menu choice on Customer Button
    // 
    // AXJST00003 - Customer Master
    //   08/31/04 - Added new fields (Alternate Salesperson, Customer Type, Property Type, Seasonal, Chain Codes) to the end
    //              of form
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type to the end of form
    // 
    // AXVB - no tag exists.
    //   20041103 - two new controls added to the form to show Balance and Balance (LCY)
    // 
    // AXMAC00012 - Add address to customer list
    //   20041124 - Added fields (Address, Address2, City, State) Contact and Phone No. were already present
    // 
    // AXVB - DS00019.
    //   20041206 - new control added to the form to show Deposit Balance (LCY)
    // 
    // AX00014JST - Routine to flag Accounts to Cash Only
    //   20060519 - Added Cash Only flag to the end of the form
    layout
    {
        addafter(Name)
        {
            field("QIX Address"; Address)
            {
                ApplicationArea = All;
            }
            field("QIX Address 2"; "Address 2")
            {
                ApplicationArea = All;
            }
            field("QIX City"; City)
            {
                ApplicationArea = All;
            }
            field("QIX County"; County)
            {
                ApplicationArea = All;
            }
        }
        addafter("Salesperson Code")
        {
            field("QIX Balance"; Balance)
            {
                ApplicationArea = All;
            }
            field("QIX Deposit Balance ($)"; "QIX Deposit Balance ($)")
            {
                ApplicationArea = All;
            }
        }
        addafter("Search Name")
        {
            field("QIX Customer Type"; "QIX Customer Type")
            {
                ApplicationArea = All;
            }
            field("QIX Property Type"; "QIX Property Type")
            {
                ApplicationArea = All;
            }
            field("QIX Seasonal"; "QIX Seasonal")
            {
                ApplicationArea = All;
            }
            field("QIX Chain Codes"; "QIX Chain Codes")
            {
                ApplicationArea = All;
            }
            field("QIX Service Type"; "QIX Service Type")
            {
                ApplicationArea = All;
            }
            field("QIX Cash Only"; "QIX Cash Only")
            {
                ApplicationArea = All;
            }
            field("QIX Alternate Salesperson Code"; "QIX Alternate Salesperson Code")
            {
                ApplicationArea = All;
            }
        }
        addafter("Credit Limit (LCY)")
        {
            field("QIX License No."; "QIX License No.")
            {
                ApplicationArea = All;
            }
            field("QIX Brewery Rep No."; "QIX Brewery Rep No.")
            {
                ApplicationArea = All;
            }
        }
    }
    actions
    {
        addafter(CustomerLedgerEntries)
        {
            action("QIX De&posit Entries")
            {
                Caption = 'De&posit Entries';
                RunObject = Page "QIX Deposit Entry";
                RunPageLink = "Customer No." = FIELD("No.");
                RunPageView = SORTING("Customer No.", "Entry No.");
                ApplicationArea = All;
            }
        }
    }
}

