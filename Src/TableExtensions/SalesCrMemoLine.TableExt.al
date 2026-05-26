tableextension 50020 "QIX Sales Cr.Memo Line" extends "Sales Cr.Memo Line"
{
    // AXJST00007 - Remote Sales Tax
    //   09/02/04 - Added new field Total Cost ($), dec
    //            - Added Total Cost ($) to list of SumIndex fields for the Primary Key
    fields
    {
        field(50100; "QIX Total Cost ($)"; Decimal)
        {
            Caption = 'Total Cost ($)';
        }
    }
}

