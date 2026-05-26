pageextension 50007 "QIX Customer Card" extends "Customer Card"
{
    // //CD  Add Deposits menu choice to Customer button
    //        Add Deposit Balance ($) field below Balance
    // 
    //  AXJST0003 - Customer Master
    //    08/31/04 - Added new tab Additional Info
    // 
    //  AXJST0004 - Service Type
    //    08/31/04 - Added Service Type to Additional Info
    // 
    //  AX00014JST - Routine to flag Accounts to Cash Only
    //    20060519 - Added Cash Only flag to General tab of the form
    // 
    // QIX-001607 - 20151207CST: add field "License No." in General tab
    // 
    // QIX-001605 - 20160502CST: add field "Brewery Rep No." in General tab
    layout
    {
        addafter("Balance Due (LCY)")
        {
            field("QIX Deposit Balance ($)"; "QIX Deposit Balance ($)")
            {
                ApplicationArea = All;
            }
        }
        addafter("Disable Search by Name")
        {
            field("QIX Cash Only"; "QIX Cash Only")
            {
                Editable = false;
                ApplicationArea = All;
            }
            field("QIX License No."; "QIX License No.")
            {
                ApplicationArea = All;
            }
            field("QIX Brewery Rep No."; "QIX Brewery Rep No.")
            {
                ApplicationArea = All;
            }
        }
        addafter(Shipping)
        {
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000012")
                {
                    ShowCaption = false;
                    field("QIX Alternate Salesperson Code"; "QIX Alternate Salesperson Code")
                    {
                        ApplicationArea = All;
                    }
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
                    field("QIX Processed"; "QIX Processed")
                    {
                        Caption = 'Uploaded to Route Administrator';
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Brewery Rep"; "QIX Brewery Rep")
                    {
                        ApplicationArea = All;
                    }
                }
                group(Cleaning)
                {

                    field("QIX Frequency"; Rec."QIX Frequency")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the value of the Frequency field.';
                    }
                    field("QIX Taps"; Rec."QIX Taps")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the value of the Taps field.';
                    }
                    field("QIX No. of Stations/Bars"; Rec."QIX No. of Stations/Bars")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the value of the No. of Stations/Bars field.';
                    }
                    field("QIX Day No."; Rec."QIX Day No.")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the value of the Day No. field.';
                    }
                    field("QIX Call No."; Rec."QIX Call No.")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies the value of the Call No. field.';
                    }
                }
            }
        }
    }
    actions
    {
        modify("Ledger E&ntries")
        {
            Promoted = true;
            PromotedCategory = Process;
        }

        addafter("Ledger E&ntries")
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