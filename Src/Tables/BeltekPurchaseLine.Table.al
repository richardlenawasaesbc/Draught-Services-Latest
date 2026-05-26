table 70033 "QIX Beltek Purchase Line"
{
    Caption = 'Beltek Purchase Line';

    fields
    {
        field(10; "PO No."; Code[20])
        {
            Caption = 'PO No.';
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
        field(40; Price; Decimal)
        {
            Caption = 'Price';
        }
        field(50; Amount; Decimal)
        {
            Caption = 'Amount';
        }
    }

    keys
    {
        key(Key1; "PO No.", "Item No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

