report 70016 "QIX Fix Search Description"
{
    Caption = 'Fix Search Description';
    ProcessingOnly = true;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem("Integer"; "Integer")
        {
            DataItemTableView = SORTING(Number);
            MaxIteration = 1;

            trigger OnAfterGetRecord()
            begin
                grecCustomer.SetCurrentKey("Search Name");
                gintPos := 0;
                if grecCustomer.Find('-') then begin
                    repeat
                        if (StrPos(grecCustomer."Search Name", '''') <> 0) then begin
                            grecCustomer."Search Name" := DelChr(grecCustomer."Search Name", '=', '''');
                            gintPos += 1;
                            grecCustomer.Modify;
                        end;
                    until grecCustomer.Next = 0;
                end;

                Message('%1 records modified', gintPos);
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

    var
        grecCustomer: Record Customer;
        gintPos: Integer;
}

