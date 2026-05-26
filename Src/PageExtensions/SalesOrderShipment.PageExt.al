pageextension 50053 "QIX Sales Order Shipment" extends "Sales Order Shipment"
{
    // AXJST00003 - Customer Master
    //   08/31/04 - Added new tab Additional Info
    //            - Added Chain Codes to the Additional Info tab
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type, Blanket Order No. to the Additional Info tab
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    // 
    // AXVB - External Document No.
    //   20041021 - The field "External Document No." is added to the form.
    layout
    {
        addafter("Tax Liable")
        {
            field("QIX Reason Code"; "Reason Code")
            {
                Editable = false;
                ApplicationArea = All;
            }
            field("QIX External Document No."; "External Document No.")
            {
                ApplicationArea = All;
            }
        }
        addafter(Shipping)
        {
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000006")
                {
                    ShowCaption = false;
                    field("QIX Chain Codes"; "QIX Chain Codes")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Service Type"; "QIX Service Type")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Blanket Order No."; "QIX Blanket Order No.")
                    {
                        ApplicationArea = All;
                    }
                }
            }
        }
    }
}

