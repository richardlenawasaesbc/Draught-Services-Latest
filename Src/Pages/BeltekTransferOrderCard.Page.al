page 70035 "QIX Beltek Transfer Order Card"
{
    Caption = 'Route Admin. Transfer Order Card';
    InsertAllowed = false;
    PageType = Document;
    SourceTable = "QIX Beltek Purchase Header";

    layout
    {
        area(content)
        {
            group(Control1)
            {
                ShowCaption = false;
                field("PO No."; "PO No.")
                {
                    ApplicationArea = All;
                }
                field("Route No."; "Route No.")
                {
                    ApplicationArea = All;
                }
                field("Warehouse No."; "Warehouse No.")
                {
                    ApplicationArea = All;
                }
                field(Date; Date)
                {
                    ApplicationArea = All;
                }
                field(Time; Time)
                {
                    ApplicationArea = All;
                }
            }
            part(Control1102631000; "QIX Beltek Transf. Line Subf.")
            {
                SubPageLink = "PO No." = FIELD("PO No.");
                ApplicationArea = All;
            }
        }
    }

    actions
    {
    }
}

