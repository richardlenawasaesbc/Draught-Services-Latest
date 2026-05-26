pageextension 50059 "QIX Sales & Receivables Setup" extends "Sales & Receivables Setup"
{
    // AXJSTDS00006 - Automatic BOM Journal on Shipping
    //   11/09/04 - Added new field Auto BOM Journal Batch to the General tab of the form
    layout
    {
        addafter("Quote Validity Calculation")
        {
            field("QIX Auto BOM Journal Batch"; "QIX Auto BOM Journal Batch")
            {
                ApplicationArea = All;
            }
        }
    }
}

