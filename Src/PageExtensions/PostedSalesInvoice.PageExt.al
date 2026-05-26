pageextension 50031 "QIX Posted Sales Invoice" extends "Posted Sales Invoice"
{
    // //CD  Add a Deposit Tab and Add the Deposit fields
    // 
    // AXJST00003 - Customer Master
    //   08/31/04 - Added Additional Info tab
    //            - Added Chain Codes, Blanket Order No. to the Additional Info tab of the form
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    // 
    // AXJST00020 - Installation Code
    //   08/31/04 - Added Installation Code to the Additional Info tab
    // 
    // AXJST00022 - Blanket Sales Order Requirements
    //   09/01/04 - Added new fields Delivery Date, Frequency, Taps, No. of Stations/Bars, Access Time
    // 
    // AXJSTDS00020 - Add Your Reference to Order Header
    //   12/01/04 - Added Your Reference (caption P.O. Number) to the General tab of the form
    layout
    {
        modify("Your Reference")
        {
            Caption = 'P.O. Number';
            Editable = false;
        }
        addafter("Responsibility Center")
        {
            field("QIX Reason Code"; "Reason Code")
            {
                Caption = 'Reason Code';
                Editable = false;
                ApplicationArea = All;
            }
        }
        addafter("Shipping and Billing")
        {
            group("QIX Deposit")
            {
                Caption = 'Deposit';
                group("QIX Control1000000010")
                {
                    ShowCaption = false;
                    field("QIX Deposit Entry No."; "QIX Deposit Entry No.")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Deposit Document No."; "QIX Deposit Document No.")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Deposit Posting Date"; "QIX Deposit Posting Date")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Deposit Amount Applied"; "QIX Deposit Amount Applied")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Multiple Deposits"; "QIX Multiple Deposits")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Deposit Correction"; "QIX Deposit Correction")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                }
            }
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000019")
                {
                    ShowCaption = false;
                    field("QIX Chain Codes"; "QIX Chain Codes")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Service Type"; "QIX Service Type")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Blanket Order No."; "QIX Blanket Order No.")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Installation Code"; "QIX Installation Code")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Delivery Day"; "QIX Delivery Day")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Frequency"; "QIX Frequency")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Taps"; "QIX Taps")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX No. of Stations/Bars"; "QIX No. of Stations/Bars")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Access Time"; "QIX Access Time")
                    {
                        ApplicationArea = All;
                    }
                }
            }
        }
    }
}

