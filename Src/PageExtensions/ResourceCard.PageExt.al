pageextension 50041 "QIX Resource Card" extends "Resource Card"
{
    layout
    {
        addafter("Base Unit of Measure")
        {
            field("QIX Processed"; "QIX Processed")
            {
                Caption = 'Imported to Beltek';
                Editable = false;
                ApplicationArea = All;
            }
        }
    }
    actions
    {
        modify(Action34)
        {
            Caption = '';
        }
    }
}

