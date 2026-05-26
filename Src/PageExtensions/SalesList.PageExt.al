pageextension 50048 "QIX Sales List" extends "Sales List"
{
    // AXJST00003 - Customer Master
    //   08/31/04 - Added Chain Codes to the end of the form
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type, Blanket Order No. to the end of the form
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    // 
    // AXJST00020 - Installation Code
    //   09/02/04 - Added Installation Code to the form
    // 
    // AXVBDS0008 - Changes to Blanket Orders
    //   20041103 - Two controls added to the form to show fields Day No and Call No "Call No."
    //   20041108 - Five controls added to the form to show the Delivery Day, Frequency, Taps, No of Stn. Bars, Access Time.
    // 
    // AXMAC00013 - Add fields to Blanket Sales Order List
    //   20041124 - Added Sell-to and Ship-to fields
    // 
    // AXMAC00015 - Add License No. to Blanket Sales Order List
    //   20041124 - Added "License No." field
    // 
    // AXJSTDS00018 - Add field Exclude From Route List to Blanket Order
    //   12/01/04 - Added new field Exclude From Route List, boolean
    // 
    // AXJSTDS00020 - Add Your Reference to Order Header
    //   12/01/04 - Added Your Reference (caption P.O. Number) to the form
    layout
    {
        modify("Sell-to Post Code")
        {
            Visible = true;
        }
        modify("Sell-to Country/Region Code")
        {
            Visible = true;
        }
        modify("Sell-to Contact")
        {
            Visible = true;
        }
        modify("Ship-to Code")
        {
            Visible = true;
        }
        modify("Ship-to Name")
        {
            Visible = true;
        }
        modify("Ship-to Post Code")
        {
            Visible = true;
        }
        modify("Ship-to Country/Region Code")
        {
            Visible = true;
        }
        modify("Ship-to Contact")
        {
            Visible = true;
        }
        addafter("Sell-to Customer Name")
        {
            field("QIX Sell-to Address"; "Sell-to Address")
            {
                ApplicationArea = All;
            }
            field("QIX Sell-to Address 2"; "Sell-to Address 2")
            {
                ApplicationArea = All;
            }
            field("QIX Sell-to City"; "Sell-to City")
            {
                ApplicationArea = All;
            }
            field("QIX Sell-to County"; "Sell-to County")
            {
                ApplicationArea = All;
            }
        }
        addafter("Sell-to Country/Region Code")
        {
            field("QIX Sell-to Contact No."; "Sell-to Contact No.")
            {
                ApplicationArea = All;
            }
        }
        addafter("Sell-to Contact")
        {
            field("QIX Your Reference"; "Your Reference")
            {
                Caption = 'P.O. Number';
                ApplicationArea = All;
            }
        }
        addafter("Ship-to Name")
        {
            field("QIX Ship-to Address"; "Ship-to Address")
            {
                ApplicationArea = All;
            }
            field("QIX Ship-to Address 2"; "Ship-to Address 2")
            {
                ApplicationArea = All;
            }
            field("QIX Ship-to City"; "Ship-to City")
            {
                ApplicationArea = All;
            }
            field("QIX Ship-to County"; "Ship-to County")
            {
                ApplicationArea = All;
            }
        }
        addafter("Ship-to Country/Region Code")
        {
            field("QIX Ship-to UPS Zone"; "Ship-to UPS Zone")
            {
                ApplicationArea = All;
            }
        }
        addafter("Currency Code")
        {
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
            field("QIX Reason Code"; "Reason Code")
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
            field("QIX Day No."; "QIX Day No.")
            {
                ApplicationArea = All;
            }
            field("QIX Call No."; "QIX Call No.")
            {
                ApplicationArea = All;
            }
            field("QIX License No."; "QIX License No.")
            {
                ApplicationArea = All;
            }
            field("QIX Exclude from Route List"; "QIX Exclude from Route List")
            {
                ApplicationArea = All;
            }
        }
    }
}

