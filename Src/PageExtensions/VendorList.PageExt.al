pageextension 50063 "QIX Vendor List" extends "Vendor List"
{
    // AXJSTMISC
    //   20051101 - Added Address and Address 2 to the list, Site (nonvisible) and State(nonvisible)
    layout
    {
        addafter(Name)
        {
            field("QIX Address"; Address)
            {
                ApplicationArea = All;
            }
            field("QIX Address 2"; "Address 2")
            {
                ApplicationArea = All;
            }
            field("QIX City"; City)
            {
                Visible = false;
                ApplicationArea = All;
            }
            field("QIX County"; County)
            {
                Visible = false;
                ApplicationArea = All;
            }
        }
    }
}

