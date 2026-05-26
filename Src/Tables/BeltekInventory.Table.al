table 70027 "QIX Beltek Inventory"
{
    Caption = 'Beltek Inventory';
    DrillDownPageID = "QIX Beltek Inventory List";
    LookupPageID = "QIX Beltek Inventory List";

    fields
    {
        field(10; "Warehouse No."; Code[20])
        {
            Caption = 'Warehouse No.';
        }
        field(20; "Item No."; Code[20])
        {
            Caption = 'Item No.';
        }
        field(25; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(30; "Qty. on Hand"; Decimal)
        {
            Caption = 'Qty. on Hand';
        }
        field(40; Error; Text[250])
        {
            Caption = 'Error';
        }
    }

    keys
    {
        key(Key1; "Warehouse No.", "Item No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

