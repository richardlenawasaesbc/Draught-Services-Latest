table 70026 "QIX Beltek Invoice Line"
{
    Caption = 'Beltek Invoice Line';

    fields
    {
        field(10; "Invoice No"; Code[20])
        {
            Caption = 'Invoice No';
        }
        field(20; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
        field(30; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
        }
        field(40; "Item No."; Code[20])
        {
            Caption = 'Item No.';
        }
        field(45; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(50; Quantity; Decimal)
        {
            Caption = 'Quantity';
        }
        field(60; "Unit Price"; Decimal)
        {
            Caption = 'Unit Price';
        }
        field(70; Type; Option)
        {
            Caption = 'Type';
            OptionCaption = ' ,Invoice,Blanket Order';
            OptionMembers = " ",Invoice,"Blanket Order";
        }
    }

    keys
    {
        key(Key1; "Invoice No", "Line No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

