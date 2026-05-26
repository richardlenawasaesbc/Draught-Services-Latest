pageextension 51065 "QIX NTN Credit Card Provider" extends "NTN Credit Card Provider"
{
    layout
    {
        addlast(General)
        {
            field("QIX Beanstream URL"; Rec."QIX Beanstream URL")
            {
                ApplicationArea = All;
            }
            field("QIX Beanstream Merchant ID"; Rec."QIX Beanstream Merchant ID")
            {
                ApplicationArea = All;
            }
            field("QIX Beanstream UserName"; Rec."QIX Beanstream UserName")
            {
                ApplicationArea = All;
            }
            field("QIX Beanstream Password"; Rec."QIX Beanstream Password")
            {
                ApplicationArea = All;
                ExtendedDatatype = Masked;
            }
            field("QIX Bambora URL"; Rec."QIX Bambora URL")
            {
                ApplicationArea = All;
                Caption = 'Bambora URL';
            }
            field("QIX Bambora PVC Operation"; Rec."QIX Bambora PVC Operation")
            {
                ApplicationArea = All;
                Caption = 'Bambora PVC Operation';
            }
            field("QIX Bambora Passcode"; Rec."QIX Bambora Passcode")
            {
                ApplicationArea = All;
                Caption = 'Bambora Passcode';
            }
        }
    }
}