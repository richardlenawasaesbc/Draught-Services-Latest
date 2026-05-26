page 70039 "QIX Signatures"
{
    Caption = 'Signatures';
    DeleteAllowed = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = Card;
    SourceTable = "QIX Beltek Signatures";
    UsageCategory = Tasks;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                group(Control1000000000)
                {
                    ShowCaption = false;
                    field("Invoice No."; "Invoice No.")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("Customer Signature"; "Customer Signature")
                    {
                        ApplicationArea = All;
                    }
                    field("Sales Signature"; "Sales Signature")
                    {
                        ApplicationArea = All;
                    }
                }
            }
        }
    }

    actions
    {
    }

    trigger OnAfterGetRecord()
    begin
        CalcFields("Customer Signature");
        CalcFields("Sales Signature");
        QIXOnAfterGetCurrRecord;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        QIXOnAfterGetCurrRecord;
    end;

    var
        SalesSignature: Integer;

    local procedure QIXOnAfterGetCurrRecord()
    begin
        xRec := Rec;
        CalcFields("Customer Signature");
        CalcFields("Sales Signature");
    end;
}

