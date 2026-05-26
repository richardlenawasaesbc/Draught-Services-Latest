pageextension 50025 "QIX Posted Purchase Invoice" extends "Posted Purchase Invoice"
{
    // AXJST00021 - Approved By on Purchase Order
    //   09/01/04 - Added new tab Addition Info and fields Approved By and Approved Date
    layout
    {
        addafter("Invoice Details")
        {
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000001")
                {
                    ShowCaption = false;
                    field("QIX Approved By"; "QIX Approved By")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Approval Date"; "QIX Approval Date")
                    {
                        ApplicationArea = All;
                    }
                }
            }
        }
    }
}

