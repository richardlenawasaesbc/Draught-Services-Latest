pageextension 50018 "QIX Item List" extends "Item List"
{
    // AXVB
    //   20041018 - new field added to the list form "Common Item no."
    // 
    // AXVB00016 - Item Card Requirements
    //   20041109 - Descriptioon 2 field is added to the form.
    //   20041112 - Item Category Code and Product Group are added to the form.
    layout
    {
        addafter(Description)
        {
            field("QIX Description 2"; "Description 2")
            {
                ApplicationArea = All;
            }
        }
        addafter("Indirect Cost %")
        {
            field("QIX Common Item No."; "Common Item No.")
            {
                ApplicationArea = All;
            }
        }
    }
}

