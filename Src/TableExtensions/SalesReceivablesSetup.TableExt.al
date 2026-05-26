tableextension 50025 "QIX Sales & Receivables Setup" extends "Sales & Receivables Setup"
{
    // AXJSTDS00006 - Automatic BOM Journal on Shipping
    //   11/09/04 - Added new field Auto BOM Journal Batch, code 10
    fields
    {
        field(50000; "QIX Auto BOM Journal Batch"; Code[10])
        {
            Caption = 'Auto BOM Journal Batch';
            Description = 'AXJSTDS00006';
        }
    }
}

