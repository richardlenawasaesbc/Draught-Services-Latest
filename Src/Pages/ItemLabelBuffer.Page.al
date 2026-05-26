page 50003 "QIX Item Label Buffer"
{
    // AX00036SHR
    //   20070814 - New Page which displays temporary records held in Item Buffer table. Used for labels.

    Caption = 'Item Label Buffer';
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = List;
    SourceTable = "QIX Item Buffer";

    layout
    {
        area(content)
        {
            repeater(Control1000000000)
            {
                ShowCaption = false;
                field("Line No."; "Line No.")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Item No."; "Item No.")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field(Description; Description)
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Original Quantity"; "Original Quantity")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Quantity to Print"; "Quantity to Print")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action("&Print")
            {
                Caption = '&Print';
                Promoted = true;
                PromotedCategory = Process;
                ApplicationArea = All;

                trigger OnAction()
                var
                    lrecTempPurchRcptLine: Record "Purch. Rcpt. Line" temporary;
                    lrecTempItem: Record Item temporary;
                begin
                    //REPORT.RUNMODAL(50004,FALSE,FALSE,Rec);
                    REPORT.RunModal(50005, true, false, Rec);
                end;
            }
        }
    }

    trigger OnClosePage()
    begin
        SetRange("User ID", UserId);
        DeleteAll;
    end;

    trigger OnOpenPage()
    begin
        SetRange("User ID", UserId);
    end;

    var
        grpt: Report "QIX Item Label via Buffer";
        grecItem: Record Item;
}

