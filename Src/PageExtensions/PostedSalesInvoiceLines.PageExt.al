pageextension 50032 "QIX Posted Sales Invoice Lines" extends "Posted Sales Invoice Lines"
{
    // AXJST00007 - Remote Sales Tax
    //   09/02/04 - Added Total Cost ($) to the form
    layout
    {
        addafter("Job No.")
        {
            field("QIX Total Cost ($)"; "QIX Total Cost ($)")
            {
                ApplicationArea = All;
            }
        }
    }
}

