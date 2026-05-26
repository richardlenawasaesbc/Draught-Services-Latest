table 70023 "QIX GRN Header Staging"
{
    Caption = 'GRN Header Staging';

    fields
    {
        field(1; "GRN No."; Code[20])
        {
            Caption = 'GRN No.';
        }
        field(2; "Delivery Note No."; Code[20])
        {
            Caption = 'Delivery Note No.';
        }
        field(3; "Purchase Order No."; Code[20])
        {
            Caption = 'Purchase Order No.';
        }
        field(4; "Order Date"; Date)
        {
            Caption = 'Order Date';
        }
        field(5; "Delivery Date"; Date)
        {
            Caption = 'Delivery Date';
        }
        field(6; "Route No."; Code[20])
        {
            Caption = 'Route No.';
        }
        field(7; "Supplier No."; Code[20])
        {
            Caption = 'Supplier No.';
        }
        field(8; "Supplier Name"; Text[30])
        {
            Caption = 'Supplier Name';
        }
        field(9; "Supplier Reference No."; Code[20])
        {
            Caption = 'Supplier Reference No.';
        }
        field(10; "Reference No."; Code[20])
        {
            Caption = 'Reference No.';
        }
        field(11; "GRN Adjust Code"; Code[20])
        {
            Caption = 'GRN Adjust Code';
        }
        field(12; "GRN Adjust Description"; Text[30])
        {
            Caption = 'GRN Adjust Description';
        }
        field(13; Comments; Text[250])
        {
            Caption = 'Comments';
        }
        field(14; Total; Decimal)
        {
            Caption = 'Total';
        }
        field(15; "Purchase Invoice No."; Code[20])
        {
            Caption = 'Purchase Invoice No.';
        }
        field(16; Reconciled; Boolean)
        {
            Caption = 'Reconciled';
        }
    }

    keys
    {
        key(Key1; "GRN No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

