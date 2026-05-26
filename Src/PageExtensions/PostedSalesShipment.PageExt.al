pageextension 50034 "QIX Posted Sales Shipment" extends "Posted Sales Shipment"
{
    // AXJST00003 - Customer Master
    //   08/31/04 - Added Additional tab to the form
    //            - Added Chain Codes to the Additional tab of the form
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type, Blanket Order No. to the Additional tab
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    // 
    // AXJST00020 - Installation Code
    //   09/01/04 - Added new field Installation Code to the Additional Info tab
    // 
    // AXJST00022 - Blanket Sales Order Requirements
    //   09/01/04 - Added new fields Delivery Date, Frequency, Taps, No. of Stations/Bars, Access Time
    // 
    // AXJSTDS00020 - Add Your Reference to Order Header
    //   12/01/04 - Added Your Reference (caption P.O. Number) to the General tab of the form
    layout
    {
        addafter("External Document No.")
        {
            field("QIX Your Reference"; "Your Reference")
            {
                Caption = 'P.O. Number';
                Editable = false;
                ApplicationArea = All;
            }
        }
        addafter("Responsibility Center")
        {
            field("QIX Reason Code"; "Reason Code")
            {
                Editable = false;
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

