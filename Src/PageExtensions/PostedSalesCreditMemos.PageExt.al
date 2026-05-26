pageextension 50029 "QIX Posted Sales Credit Memos" extends "Posted Sales Credit Memos"
{
    // AXJST00003 - Customer Master
    //   08/31/04 - Added Chain Codes to the form
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type, Blanket Order No. to the form
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    // 
    // AXJST00020 - Installation Code
    //   09/02/04 - Added Installation Code to the form
    // 
    // AXJSTDS00020 - Add Your Reference to Order Header
    //   12/01/04 - Added Your Reference (caption P.O. Number) and External Document No. to the form
    layout
    {
        addafter("Sell-to Contact")
        {
            field("QIX External Document No."; "External Document No.")
            {
                ApplicationArea = All;
            }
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
            field("QIX Reason Code"; "Reason Code")
            {
                ApplicationArea = All;
            }
            field("QIX Installation Code"; "QIX Installation Code")
            {
                ApplicationArea = All;
            }
        }
    }
}

