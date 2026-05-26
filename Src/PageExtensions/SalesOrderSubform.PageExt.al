pageextension 50057 "QIX Sales Order Subform" extends "Sales Order Subform"
{
    layout
    {
        addfirst(Control1)
        {
            field("QIX Price Discrepancy"; "QIX Price Discrepancy")
            {
                ApplicationArea = All;
            }
        }
    }
}

