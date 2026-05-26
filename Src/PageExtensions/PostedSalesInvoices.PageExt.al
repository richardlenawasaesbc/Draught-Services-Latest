pageextension 50033 "QIX Posted Sales Invoices" extends "Posted Sales Invoices"
{
    // AXJST00003 - Customer Master
    //   08/31/04 - Added Chain Codes to the form
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type, Blanket Order No. to the form
    // 
    // AXJST00007 - Remote Sales Tax
    //   08/31/04 - Added Tax Area Code to the form
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    // 
    // AXJST00020 - Installation Code
    //   09/01/04 - Added Installation Code to the form
    // 
    // AXJST00007 - Remote Sales Tax
    //   09/02/04 - Added Total Cost ($) to the form
    // 
    // AXJST00020 - Installation Code
    //   09/02/04 - Added Installation Code to the form
    // 
    // AXVB00020 - Installation Code
    //   11/22/04 - Removed Installation Code to the form. Two instances is too much.
    // 
    // AXJSTDS00020 - Add Your Reference to Order Header
    //   12/01/04 - Added Your Reference (caption P.O. Number) and External Document No. to the form
    layout
    {
        addafter("Amount Including VAT")
        {
            field("QIX Tax Area Code"; "Tax Area Code")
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
        addafter("No. Printed")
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
            field("QIX Installation Code"; "QIX Installation Code")
            {
                ApplicationArea = All;
            }
            field("QIX Reason Code"; "Reason Code")
            {
                ApplicationArea = All;
            }
            field("QIX Total Cost ($)"; "QIX Total Cost ($)")
            {
                DrillDownPageID = "Posted Sales Invoice Lines";
                ApplicationArea = All;
            }
        }
    }
}

