report 50083 "QIX Remove App. to Dep. Entry"
{
    // QIX03.01.02 GS 20180802: Report created to clear residual values "Apply-to Deposit Entry No." for some records that were already applied
    // QIX03.01.03 CST 20180808: Add Read/Modify Permission for Cust. Ledger Entry

    Caption = 'Remove Apply to Deposit Entry';
    Permissions = TableData "Cust. Ledger Entry" = rm;
    ProcessingOnly = true;

    dataset
    {
        dataitem("Cust. Ledger Entry"; "Cust. Ledger Entry")
        {
            DataItemTableView = SORTING("Entry No.") WHERE("Entry No." = FILTER(4660899 | 4688736 | 4465969 | 5730850));

            trigger OnAfterGetRecord()
            begin
                "Cust. Ledger Entry"."QIX Apply-to Deposit Entry No." := 0;
                Modify(false);
            end;

            trigger OnPostDataItem()
            begin

                Message('Records updated');
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
    }
}

