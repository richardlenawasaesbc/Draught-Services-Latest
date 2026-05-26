tableextension 50055 "QIX NTN Web Order Detail Ext" extends "NTN Web Order Detail"
{
    fields
    {
        field(50000; "QIX Pmt CC Authorization Code"; Text[50])
        {
            Caption = 'Payment CC Authorization Code';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50001; "QIX Pmt CC Response Code"; Text[50])
        {
            Caption = 'Payment CC Response Code';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50002; "QIX Pmt CC Response Message"; Text[80])
        {
            Caption = 'Payment CC Response Message';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50003; "QIX Pmt CC Transaction ID"; Text[50])
        {
            Caption = 'Payment CC Transaction ID';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50004; "QIX Pmt CC Trans Reference No."; Text[50])
        {
            Caption = 'Payment CC Transaction Reference No.';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50007; "QIX Last Error Code"; Code[50])
        {
            Caption = 'Last Error Code';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50008; "QIX Last Error Text"; Text[250])
        {
            Caption = 'Last Error Text';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50009; "QIX Card Charged"; Boolean)
        {
            Caption = 'Card Charged';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50016; "QIX Last Processing DateTime"; DateTime)
        {
            Caption = 'Last Processing DateTime';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50017; "QIX Payment DateTime"; Text[25])
        {
            Caption = 'Payment DateTime';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50018; "QIX CC Payment Amount"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'CC Payment Amount';
            Editable = false;
        }
    }
}