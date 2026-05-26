pageextension 50047 "QIX Sales Invoice Subform" extends "Sales Invoice Subform"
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

