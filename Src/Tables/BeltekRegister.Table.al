table 70034 "QIX Beltek Register"
{
    // QIX01.01.01 02/06/15 1CF_MBE Upgrade to NAV2015
    //                           Field "User ID" code 20 changed to code 50

    Caption = 'Beltek Register';
    DrillDownPageID = "QIX Beltek Registers";
    LookupPageID = "QIX Beltek Registers";
    PasteIsValid = false;

    fields
    {
        field(10; "No."; Integer)
        {
            Caption = 'No.';
        }
        field(20; "From Doc. No."; Code[20])
        {
            Caption = 'From Doc. No.';
        }
        field(30; "To Doc. No."; Code[20])
        {
            Caption = 'To Doc. No.';
        }
        field(40; "Creation Date"; Date)
        {
            Caption = 'Creation Date';
        }
        field(50; Type; Option)
        {
            Caption = 'Type';
            OptionCaption = 'Order,Invoice,Transfer';
            OptionMembers = "Order",Invoice,Transfer;
        }
        field(60; "User ID"; Code[50])
        {
            Caption = 'User ID';
        }
    }

    keys
    {
        key(Key1; "No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

