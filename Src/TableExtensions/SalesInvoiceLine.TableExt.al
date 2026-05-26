tableextension 50023 "QIX Sales Invoice Line" extends "Sales Invoice Line"
{
    // AXJST00007 - Remote Sales Tax
    //   09/02/04 - Added new field Total Cost ($), dec
    //            - Added Total Cost ($) to list of SumIndex fields for the Primary Key
    fields
    {
        field(50000; "QIX Original Unit Price"; Decimal)
        {
            Caption = 'Original Unit Price';
            Editable = false;
        }
        field(50001; "QIX Price Discrepancy"; Boolean)
        {
            Caption = 'Price Discrepancy';
        }
        field(50100; "QIX Total Cost ($)"; Decimal)
        {
            Caption = 'Total Cost ($)';
        }
    }
}

