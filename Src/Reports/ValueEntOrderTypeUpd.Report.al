report 50090 "QIX Value Ent. Order Type Upd"
{
    // QIX01.01.16 20160205 MST - UC-001626 - New Report

    Caption = 'Value Entry Order Type Update';
    Permissions = TableData "Value Entry" = rm;
    ProcessingOnly = true;

    dataset
    {
        dataitem("Item Ledger Entry"; "Item Ledger Entry")
        {
            DataItemTableView = WHERE("Order Type" = FILTER(Transfer));
            RequestFilterFields = "Item No.";

            trigger OnAfterGetRecord()
            var
                lrecValueEntry: Record "Value Entry";
            begin
                lrecValueEntry.SetFilter("Item Ledger Entry No.", '%1', "Entry No.");
                lrecValueEntry.ModifyAll("Order Type", "Order Type");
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

