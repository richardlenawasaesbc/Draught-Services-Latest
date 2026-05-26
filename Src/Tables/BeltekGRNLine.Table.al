table 70031 "QIX Beltek GRN Line"
{
    Caption = 'Beltek GRN Line';

    fields
    {
        field(10; "GRN No."; Code[20])
        {
            Caption = 'GRN No.';
        }
        field(20; "Item No."; Code[20])
        {
            Caption = 'Item No.';
        }
        field(25; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(30; Quantity; Decimal)
        {
            Caption = 'Quantity';
        }
        field(40; Error; Text[240])
        {
            Caption = 'Error';
        }
    }

    keys
    {
        key(Key1; "GRN No.", "Item No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

