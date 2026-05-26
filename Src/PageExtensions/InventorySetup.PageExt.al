pageextension 50016 "QIX Inventory Setup" extends "Inventory Setup"
{
    // AX00036SHR
    //   20071022 - Added field ADCS Journal Template Name to form
    layout
    {
        addafter("Prevent Negative Inventory")
        {
            field("QIX ADCS Journal Template Name"; "QIX ADCS Journal Template Name")
            {
                ApplicationArea = All;
            }
        }
    }
}

