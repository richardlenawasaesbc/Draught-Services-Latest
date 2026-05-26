pageextension 50038 "QIX Purchase Credit Memo" extends "Purchase Credit Memo"
{
    // AXJST00021 - Approved By on Purchase Order
    //   09/01/04 - Added new tab Addition Info and fields Approved By and Approved Date
    layout
    {
        addafter("Electronic Invoice")
        {
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000003")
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

