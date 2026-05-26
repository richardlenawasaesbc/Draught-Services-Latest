xmlport 70015 "QIX Cust. Search Name Import"
{
    Caption = 'Customer Search Name Import';
    DefaultFieldsValidation = false;
    Direction = Import;
    FieldDelimiter = '<None>';
    FieldSeparator = '<TAB>';
    Format = VariableText;
    UseRequestPage = true;

    schema
    {
        textelement(Root)
        {
            MinOccurs = Zero;
            tableelement(integer; Integer)
            {
                MinOccurs = Zero;
                XmlName = 'Integer';
                SourceTableView = SORTING(Number) WHERE(Number = CONST(1));
                textelement(gtxtCustNo_node)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        Evaluate(gtxtCustNo, gtxtCustNo_node);
                    end;
                }
                textelement(gtxtSearchName_node)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        Evaluate(gtxtSearchName, gtxtSearchName_node);
                    end;
                }
                textelement(gtxtSkip_node)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        Evaluate(gtxtSkip, gtxtSkip_node);
                    end;
                }
                textelement(gtxtSkip_node2)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        Evaluate(gtxtSkip, gtxtSkip_node2);
                    end;
                }
                textelement(gtxtSkip_node3)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        Evaluate(gtxtSkip, gtxtSkip_node3);
                    end;
                }
                textelement(gtxtSkip_node4)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        Evaluate(gtxtSkip, gtxtSkip_node4);
                    end;
                }
                textelement(gtxtSkip_node5)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        Evaluate(gtxtSkip, gtxtSkip_node5);
                    end;
                }
                textelement(gtxtSkip_node6)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        Evaluate(gtxtSkip, gtxtSkip_node6);
                    end;
                }

                trigger OnBeforeInsertRecord()
                begin
                    with Integer do begin
                        if NotFirstRecord = false then begin
                            gintCount := 0;
                        end;
                        NotFirstRecord := true;
                    end;
                    if grecCustomer.Get(gtxtCustNo) then begin
                        grecCustomer.Validate("Search Name", gtxtSearchName);
                        grecCustomer.Modify;
                        gintCount += 1;
                    end;
                end;
            }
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

    trigger OnPostXmlPort()
    begin
        with Integer do begin
            Message('Process Complete. %1 Customer records modified.', gintCount);
        end;
    end;

    var
        grecCustomer: Record Customer;
        gtxtCustNo: Text[30];
        gtxtSearchName: Text[30];
        gtxtSkip: Text[50];
        gintCount: Integer;
        NotFirstRecord: Boolean;
}

