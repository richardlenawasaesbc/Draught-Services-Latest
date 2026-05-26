page 50009 "QIX Licensee Customers"
{
    // DVPLW20171211 - Added new page for Molson webiste
    // DVPDS20180411 - Updated to use a new ID to match the table ID (from 50010 to 50009)

    Caption = 'Licensee Customers';
    PageType = List;
    SourceTable = "QIX Licensee Customer";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Rep Customer No."; "Rep Customer No.")
                {
                    Visible = false;
                    ApplicationArea = All;
                }
                field("Licensee Customer No."; "Licensee Customer No.")
                {
                    ApplicationArea = All;
                }
                field("Rep Customer Name"; "Rep Customer Name")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Licensee Customer Name"; "Licensee Customer Name")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field(Note; Note)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
    }
}

