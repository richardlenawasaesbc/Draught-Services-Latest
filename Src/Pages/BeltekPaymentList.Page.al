page 70032 "QIX Beltek Payment List"
{
    Caption = 'Route Admin. Payment List';
    Editable = true;
    PageType = List;
    SourceTable = "QIX Beltek Payments";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                Editable = false;
                ShowCaption = false;
                field("Receipt No."; "Receipt No.")
                {
                    ApplicationArea = All;
                }
                field("Invoice No."; "Invoice No.")
                {
                    ApplicationArea = All;
                }
                field("Route No."; "Route No.")
                {
                    ApplicationArea = All;
                }
                field("Customer No."; "Customer No.")
                {
                    ApplicationArea = All;
                }
                field("Date Created"; "Date Created")
                {
                    ApplicationArea = All;
                }
                field("Cash Amount"; "Cash Amount")
                {
                    ApplicationArea = All;
                }
                field("Cheque Amount"; "Cheque Amount")
                {
                    ApplicationArea = All;
                }
                field("Cheque No."; "Cheque No.")
                {
                    ApplicationArea = All;
                }
                field("Debit Amount"; "Debit Amount")
                {
                    ApplicationArea = All;
                }
                field("Credit Card Amount"; "Credit Card Amount")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(navigation)
        {
            group("&Functions")
            {
                Caption = '&Functions';
                action("Delete Record")
                {
                    Caption = 'Delete Record';
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        Rec.MarkedOnly(true);
                        Rec.DeleteAll;
                        Rec.ClearMarks;
                        Rec.MarkedOnly(false);
                    end;
                }
            }
        }
    }
}

