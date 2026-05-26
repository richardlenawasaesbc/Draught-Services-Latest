page 70027 "QIX Beltek Inventory List"
{
    Caption = 'Route Admin. Inventory List';
    PageType = List;
    SourceTable = "QIX Beltek Inventory";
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
                field("Warehouse No."; "Warehouse No.")
                {
                    ApplicationArea = All;
                }
                field("Item No."; "Item No.")
                {
                    ApplicationArea = All;
                }
                field(Description; Description)
                {
                    ApplicationArea = All;
                }
                field("Qty. on Hand"; "Qty. on Hand")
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

