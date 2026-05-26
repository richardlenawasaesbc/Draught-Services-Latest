tableextension 50059 "QIX NTN Credit Card Provider" extends "NTN Credit Card Provider"
{
    fields
    {
        field(50000; "QIX Beanstream URL"; Text[250])
        {
            Caption = 'Beanstream URL';
            Description = 'DVPBR20160606 - Request by Qixas; used only in NAV for Credit Card Settlement';
        }
        field(50001; "QIX Beanstream Merchant ID"; Text[9])
        {
            Caption = 'Beanstream Merchant ID';
            Description = 'DVPBR20160606 - Request by Qixas; used only in NAV for Credit Card Settlement';
        }
        field(50002; "QIX Beanstream UserName"; Text[16])
        {
            Caption = 'Beanstream UserName';
            Description = 'DVPBR20160606 - Request by Qixas; used only in NAV for Credit Card Settlement';
        }
        field(50003; "QIX Beanstream Password"; Text[16])
        {
            Caption = 'Beanstream Password';
            Description = 'DVPBR20160606 - Request by Qixas; used only in NAV for Credit Card Settlement';
            ExtendedDatatype = Masked;
        }
        field(50004; "QIX Bambora URL"; Text[50])
        {
            Caption = 'Bambora URL';
            DataClassification = CustomerContent;
        }
        field(50005; "QIX Bambora PVC Operation"; Text[50])
        {
            Caption = 'Bambora PVC Operation';
            DataClassification = CustomerContent;
        }
        field(50006; "QIX Bambora Passcode"; Text[80])
        {
            Caption = 'Bambora Passcode';
            DataClassification = CustomerContent;
            ExtendedDatatype = Masked;
        }
    }
}