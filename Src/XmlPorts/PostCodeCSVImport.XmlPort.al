xmlport 50099 "QIX Post Code CSV Import"
{
    Caption = 'Post Code CSV Import';
    Direction = Import;
    FieldDelimiter = '<None>';
    Format = VariableText;

    schema
    {
        textelement(Root)
        {
            MinOccurs = Zero;
            tableelement(integer; Integer)
            {
                AutoSave = false;
                MinOccurs = Once;
                XmlName = 'Integer';
                SourceTableView = SORTING(Number) WHERE(Number = CONST(1));
                textelement(gtxtPostCode)
                {
                }
                textelement(gtxtPostCity)
                {
                    MinOccurs = Zero;
                }
                textelement(gtxtSearchCity)
                {
                    MinOccurs = Zero;
                }
                textelement(gtxtCountryRegionCode)
                {
                    MinOccurs = Zero;
                }
                textelement(gtxtCountyCode)
                {
                    MinOccurs = Zero;
                }

                trigger OnBeforeInsertRecord()
                begin
                    with Integer do begin
                        if gtxtPostCode = 'Code' then
                            currXMLport.Skip
                        else
                            ImportRecords;
                    end;

                    Clear(gtxtPostCode);
                    Clear(gtxtPostCity);
                    Clear(gtxtSearchCity);
                    Clear(gtxtCountryRegionCode);
                    Clear(gtxtCountyCode);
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
        if (RecordImportedCount > 0) then
            Message('%1 Post Code records were successfully imported.', RecordImportedCount);

        if (RecordSkippedCount > 0) then
            Message('%1 Post Code records were skipped.', RecordSkippedCount);
    end;

    var
        RecordImportedCount: Integer;
        RecordSkippedCount: Integer;

    local procedure ImportRecords()
    var
        lrecPostCode: Record "Post Code";
        ltxtPostCity: Text[30];
        ltxtPostCode: Code[7];
    begin
        if gtxtPostCode = '' then
            exit;
        if gtxtPostCity = '' then
            exit;

        ltxtPostCity := DelStr(gtxtPostCity, 31);

        case UpperCase(gtxtCountryRegionCode) of
            '', 'CANADA', 'CA':
                begin
                    if StrLen(gtxtPostCode) = 7 then begin
                        ltxtPostCode := gtxtPostCode;
                    end else begin
                        ltxtPostCode := CopyStr(gtxtPostCode, 1, 3) + ' ' + CopyStr(gtxtPostCode, 4, 6);
                    end;
                end;
            'US', 'USA':
                begin
                end;
            else
                ltxtPostCode := gtxtPostCode;
        end;

        lrecPostCode.Reset;
        if not lrecPostCode.Get(ltxtPostCode, ltxtPostCity) then begin
            with lrecPostCode do begin
                Reset;
                Init;
                /*
                VALIDATE(Code, ltxtPostCode);
                VALIDATE(City, ltxtPostCity);
                VALIDATE(County, DELSTR(gtxtCountyCode, 31));
                */
                Code := ltxtPostCode;
                City := ltxtPostCity;
                "Search City" := City;
                County := DelStr(gtxtCountyCode, 31);

                Insert;

                RecordImportedCount += 1;
            end;
        end else
            RecordSkippedCount += 1;

    end;
}

