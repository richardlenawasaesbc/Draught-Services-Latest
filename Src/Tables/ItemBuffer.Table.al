table 50001 "QIX Item Buffer"
{
    // AX00036SHR
    //   20070814 - New table for temporary holding a listing of items and quantities to allow user to print labels.
    // QIX01.01.01 02/06/15 1CF_MBE Upgrade to NAV2015
    //   Field "User ID" code 20 changed to code 50

    Caption = 'Item Buffer';

    fields
    {
        field(1; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
        field(2; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            TableRelation = Item;
        }
        field(3; Description; Text[30])
        {
            Caption = 'Description';
        }
        field(4; "User ID"; Code[50])
        {
            Caption = 'User ID';
            TableRelation = "User Setup";
        }
        field(5; "Original Quantity"; Integer)
        {
            Caption = 'Original Quantity';
        }
        field(6; "Quantity to Print"; Integer)
        {
            Caption = 'Quantity to Print';
        }
    }

    keys
    {
        key(Key1; "Line No.", "User ID")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

