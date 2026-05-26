pageextension 50026 "QIX Posted Purchase Receipt" extends "Posted Purchase Receipt"
{
    // AXJST00021 - Approved By on Purchase Order
    //   09/01/04 - Added new tab Addition Info and fields Approved By and Approved Date
    // 
    // AX00036SHR
    //   20070814 - Added new menu item 'Create Labels' and seperator to Functions Button.
    // 
    // QIX01.01.01 20/05/2015 1CF_MBE Upgrade to NAV2015
    //                             ActionGroup created - Functions
    layout
    {
        addafter(Shipping)
        {
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000002")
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
    actions
    {
        addafter("&Receipt")
        {
            group("QIX Functions")
            {
                Caption = 'Functions';
            }
            action("QIX Create &Labels")
            {
                Caption = 'Create &Labels';
                ApplicationArea = All;

                trigger OnAction()
                var
                    lrecPurchRcptLine: Record "Purch. Rcpt. Line";
                    lrecTempPurchRcptLine: Record "Purch. Rcpt. Line" temporary;
                    lrecItemBuffer: Record "QIX Item Buffer";
                    ltconNoItems: Label 'No Items exist on the Purchase Receipt.';
                begin
                    lrecItemBuffer.Reset;
                    lrecItemBuffer.SetRange("User ID", UserId);
                    lrecItemBuffer.DeleteAll;
                    lrecPurchRcptLine.Reset;
                    lrecPurchRcptLine.SetRange("Document No.", "No.");
                    lrecPurchRcptLine.SetRange(Type, lrecPurchRcptLine.Type::Item);
                    if lrecPurchRcptLine.Find('-') then begin
                        repeat
                            lrecItemBuffer."Line No." := lrecPurchRcptLine."Line No.";
                            lrecItemBuffer."Item No." := lrecPurchRcptLine."No.";
                            lrecItemBuffer.Description := lrecPurchRcptLine.Description;
                            lrecItemBuffer."User ID" := UserId;
                            lrecItemBuffer."Original Quantity" := lrecPurchRcptLine.Quantity;
                            //lrecItemBuffer."Quantity to Print" := lrecPurchRcptLine.Quantity;
                            lrecItemBuffer."Quantity to Print" := 1;
                            lrecItemBuffer.Insert;
                        until lrecPurchRcptLine.Next = 0;
                        PAGE.Run(50003, lrecItemBuffer);
                    end else begin
                        Error(ltconNoItems);
                    end;
                end;
            }
        }
    }
}

