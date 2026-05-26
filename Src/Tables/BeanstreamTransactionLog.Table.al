table 70005 "QIX Beanstream Transaction Log"
{
    Caption = 'Beanstream Transaction Log';

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
            Caption = 'Entry No.';
        }
        field(2; "Document Type"; Option)
        {
            Caption = 'Document Type';
            OptionCaption = ' ,Order,Invoice,Payment,Refund';
            OptionMembers = " ","Order",Invoice,Payment,Refund;
        }
        field(3; "Document No."; Code[20])
        {
            Caption = 'Document No.';
        }
        field(4; "Account Type"; Option)
        {
            Caption = 'Account Type';
            OptionCaption = 'Customer,Vendor,Contact';
            OptionMembers = Customer,Vendor,Contact;
        }
        field(5; "Account No."; Code[20])
        {
            Caption = 'Account No.';
            TableRelation = IF ("Account Type" = CONST(Customer)) Customer
            ELSE
            IF ("Account Type" = CONST(Vendor)) Vendor;
        }
        field(6; "Original CC Transaction ID"; Text[20])
        {
            Caption = 'Original CC Transaction ID';
        }
        field(7; "Payment Amount"; Decimal)
        {
            Caption = 'Payment Amount';
        }
        field(8; "Pre-Authorization Payment Date"; Date)
        {
            Caption = 'Pre-Authorization Payment Date';
        }
        field(9; "Pre-Authorization Payment Time"; Time)
        {
            Caption = 'Pre-Authorization Payment Time';
        }
        field(10; "Merchant ID"; Code[10])
        {
            Caption = 'Merchant ID';
        }
        field(11; "Pre-Authorization Amount"; Decimal)
        {
            Caption = 'Pre-Authorization Amount';
        }
        field(12; "Reference No."; Code[20])
        {
            Caption = 'Reference No.';
        }
        field(15; "Outbound Request Message"; BLOB)
        {
            Caption = 'Outbound Request Message';
        }
        field(16; "Inbound Response Message"; BLOB)
        {
            Caption = 'Inbound Response Message';
        }
        field(20; "Payment Date"; Date)
        {
            Caption = 'Payment Date';
        }
        field(21; "Payment Time"; Time)
        {
            Caption = 'Payment Time';
        }
        field(22; "Transaction Approval"; Text[5])
        {
            Caption = 'Transaction Approval';
        }
        field(23; "Message Text"; Text[250])
        {
            Caption = 'Message Text';
        }
        field(24; "Message ID"; Text[10])
        {
            Caption = 'Message ID';
        }
        field(25; "Error Type"; Text[5])
        {
            Caption = 'Error Type';
        }
        field(26; "Error Fields"; Text[250])
        {
            Caption = 'Error Fields';
        }
        field(27; "Authorization Code"; Text[10])
        {
            Caption = 'Authorization Code';
        }
        field(28; "Approval Transaction ID"; Text[10])
        {
            Caption = 'Approval Transaction ID';
        }
        field(29; "Approval Amount"; Decimal)
        {
            Caption = 'Approval Amount';
        }
    }

    keys
    {
        key(Key1; "Entry No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

