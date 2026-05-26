report 50096 "QIX Transfer Order DS fin"
{
    // QIX01.01.01 02/06/15 1CF_MBE Upgrade to NAV2015
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/TransferOrderDSfin.rdlc';

    Caption = 'Transfer Order';
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem("Transfer Header"; "Transfer Header")
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Transfer-from Code", "Transfer-to Code";
            RequestFilterHeading = 'Transfer Order';
            column(Transfer_Header_ID; Transfer_Header_ID)
            {
            }
            dataitem(CopyLoop; "Integer")
            {
                DataItemTableView = SORTING(Number);
                column(CopyLoop_ID; CopyLoop_ID)
                {
                }
                dataitem(PageLoop; "Integer")
                {
                    DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                    column(PageLoop_ID; PageLoop_ID)
                    {
                    }
                    column(PageLoop_ID2; 'DI')
                    {
                    }
                    column(STRSUBSTNO_Text001_CopyText_; StrSubstNo(Text001, CopyText))
                    {
                    }
                    column(STRSUBSTNO_Text002_FORMAT_CurrReport_PAGENO__; Text002)
                    {
                    }
                    column(TransferToAddr_1_________Transfer_Header___Transfer_to_Code_; TransferToAddr[1] + '   ' + "Transfer Header"."Transfer-to Code")
                    {
                    }
                    column(TransferFromAddr_1_________Transfer_Header___Transfer_from_Code_; TransferFromAddr[1] + '   ' + "Transfer Header"."Transfer-from Code")
                    {
                    }
                    column(TransferToAddr_2_; TransferToAddr[2])
                    {
                    }
                    column(TransferFromAddr_2_; TransferFromAddr[2])
                    {
                    }
                    column(TransferToAddr_3_; TransferToAddr[3])
                    {
                    }
                    column(TransferFromAddr_3_; TransferFromAddr[3])
                    {
                    }
                    column(TransferToAddr_4_; TransferToAddr[4])
                    {
                    }
                    column(TransferFromAddr_4_; TransferFromAddr[4])
                    {
                    }
                    column(TransferToAddr_5_; TransferToAddr[5])
                    {
                    }
                    column(TransferToAddr_6_; TransferToAddr[6])
                    {
                    }
                    column(Transfer_Header___In_Transit_Code_; "Transfer Header"."In-Transit Code")
                    {
                        IncludeCaption = true;
                    }
                    column(FORMAT__Transfer_Header___Posting_Date__0_4_; Format("Transfer Header"."Posting Date", 0, 4))
                    {
                    }
                    column(TransferToAddr_7_; TransferToAddr[7])
                    {
                    }
                    column(TransferToAddr_8_; TransferToAddr[8])
                    {
                    }
                    column(TransferFromAddr_5_; TransferFromAddr[5])
                    {
                    }
                    column(TransferFromAddr_6_; TransferFromAddr[6])
                    {
                    }
                    column(CompanyInformation_Picture; CompanyInformation.Picture)
                    {
                    }
                    column(Transfer_Header___No_______; '*' + "Transfer Header"."No." + '*')
                    {
                    }
                    dataitem(DimensionLoop1; "Integer")
                    {
                        DataItemLinkReference = "Transfer Header";
                        DataItemTableView = SORTING(Number) WHERE(Number = FILTER(1 ..));
                        column(DimensionLoop1_ID; DimensionLoop1_ID)
                        {
                        }
                        column(DimText; DimText)
                        {
                        }
                        column(Dim1Number; Number)
                        {
                        }

                        trigger OnAfterGetRecord()
                        begin
                            DimensionLoop1_ID += 1;
                            if Number = 1 then begin
                                if not DimSetEntry1.FindSet then
                                    CurrReport.Break;
                            end else
                                if not Continue then
                                    CurrReport.Break;

                            Clear(DimText);
                            Continue := false;
                            repeat
                                OldDimText := DimText;
                                if DimText = '' then
                                    DimText := StrSubstNo(
                                      '%1 - %2', DimSetEntry1."Dimension Code", DimSetEntry1."Dimension Value Code")
                                else
                                    DimText :=
                                      StrSubstNo(
                                        '%1; %2 - %3', DimText,
                                        DimSetEntry1."Dimension Code", DimSetEntry1."Dimension Value Code");
                                if StrLen(DimText) > MaxStrLen(OldDimText) then begin
                                    DimText := OldDimText;
                                    Continue := true;
                                    exit;
                                end;
                            until DimSetEntry1.Next = 0;
                        end;

                        trigger OnPreDataItem()
                        begin
                            Clear(DimensionLoop1_ID);
                            if not ShowInternalInfo then
                                CurrReport.Break;
                        end;
                    }
                    dataitem("Transfer Line"; "Transfer Line")
                    {
                        DataItemLink = "Document No." = FIELD("No.");
                        DataItemLinkReference = "Transfer Header";
                        DataItemTableView = SORTING("Document No.", "Line No.") WHERE("Derived From Line No." = CONST(0));
                        column(Transfer_Line_ID; Transfer_Line_ID)
                        {
                        }
                        column(Transfer_Line_ID2; 'DI')
                        {
                        }
                        column(Transfer_Line__Item_No__; "Item No.")
                        {
                            IncludeCaption = true;
                        }
                        column(Description_______Description2ToPrint; Description + '  ' + Description2ToPrint)
                        {
                        }
                        column(Transfer_Line_Quantity; Quantity)
                        {
                        }
                        column(Transfer_Line__Unit_of_Measure_; "Unit of Measure")
                        {
                            IncludeCaption = true;
                        }
                        column(Transfer_Line__Quantity_Shipped_; "Quantity Shipped")
                        {
                            IncludeCaption = true;
                        }
                        column(ProductGroupToPrint; ProductGroupToPrint)
                        {
                        }
                        column(ItemCategoryToPrint; ItemCategoryToPrint)
                        {
                        }
                        column(ShipmentMethod_Description; ShipmentMethod.Description)
                        {
                        }
                        dataitem(DimensionLoop2; "Integer")
                        {
                            DataItemTableView = SORTING(Number) WHERE(Number = FILTER(1 ..));
                            column(DimensionLoop2_ID; DimensionLoop2_ID)
                            {
                            }
                            column(DimText_Control82; DimText)
                            {
                            }
                            column(Dim2Number; Number)
                            {
                            }

                            trigger OnAfterGetRecord()
                            begin
                                DimensionLoop2_ID += 1;
                                if Number = 1 then begin
                                    if not DimSetEntry2.FindSet then
                                        CurrReport.Break;
                                end else
                                    if not Continue then
                                        CurrReport.Break;

                                Clear(DimText);
                                Continue := false;
                                repeat
                                    OldDimText := DimText;
                                    if DimText = '' then
                                        DimText := StrSubstNo(
                                          '%1 - %2', DimSetEntry2."Dimension Code", DimSetEntry2."Dimension Value Code")
                                    else
                                        DimText :=
                                          StrSubstNo(
                                            '%1; %2 - %3', DimText,
                                            DimSetEntry2."Dimension Code", DimSetEntry2."Dimension Value Code");
                                    if StrLen(DimText) > MaxStrLen(OldDimText) then begin
                                        DimText := OldDimText;
                                        Continue := true;
                                        exit;
                                    end;
                                until DimSetEntry2.Next = 0;
                            end;

                            trigger OnPreDataItem()
                            begin
                                Clear(DimensionLoop2_ID);
                                if not ShowInternalInfo then
                                    CurrReport.Break;
                            end;
                        }

                        trigger OnAfterGetRecord()
                        begin
                            Transfer_Line_ID += 1;
                            DimSetEntry2.SetRange("Dimension Set ID", "Dimension Set ID");

                            ItemDetail.Init;
                            ItemCategoryToPrint := '';
                            ProductGroupToPrint := '';
                            Description2ToPrint := '';

                            if ItemDetail.Get("Transfer Line"."Item No.") then begin
                                SetItemCategoryToPrint();
                                Description2ToPrint := ItemDetail."Description 2";
                            end;
                        end;

                        trigger OnPreDataItem()
                        begin
                            Clear(Transfer_Line_ID);
                        end;
                    }

                    trigger OnAfterGetRecord()
                    begin
                        PageLoop_ID += 1;
                    end;

                    trigger OnPreDataItem()
                    begin
                        Clear(PageLoop_ID);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    CopyLoop_ID += 1;
                    if Number > 1 then
                        CopyText := Text000;
                end;

                trigger OnPreDataItem()
                begin
                    Clear(CopyLoop_ID);
                    NoOfLoops := Abs(NoOfCopies) + 1;
                    CopyText := '';
                    SetRange(Number, 1, NoOfLoops);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Transfer_Header_ID += 1;
                DimSetEntry1.SetRange("Dimension Set ID", "Dimension Set ID");

                FormatAddr.TransferHeaderTransferFrom(TransferFromAddr, "Transfer Header");
                FormatAddr.TransferHeaderTransferTo(TransferToAddr, "Transfer Header");

                if not ShipmentMethod.Get("Shipment Method Code") then
                    ShipmentMethod.Init;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Transfer_Header_ID);
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(NoOfCopies; NoOfCopies)
                    {
                        Caption = 'No. of Copies';
                        ApplicationArea = All;
                    }
                    field(ShowInternalInfo; ShowInternalInfo)
                    {
                        Caption = 'Show Internal Information';
                        ApplicationArea = All;
                    }
                }
            }
        }

        actions
        {
        }
    }

    labels
    {
        Email__draught_thebeerstore_caCaptionLbl = 'Email: draught@thebeerstore.ca';
        TOLL_FREE__1_800_668_4718CaptionLbl = 'TOLL FREE: 1.800.668.4718';
        PHONE__905_829_9015__FAX__905_829_9054CaptionLbl = 'PHONE: 905 829-9015  FAX: 905 829-9054';
        GST_REGISTRATION_NO__R120989330CaptionLbl = 'GST REGISTRATION NO. R120989330';
        Header_DimensionsCaptionLbl = 'Header Dimensions';
        DescriptionCaptionLbl = 'Description';
        QtyCaptionLbl = 'Qty';
        Item_Categ____Product_GroupCaptionLbl = 'Item Categ. / Product Group';
        ShipmentMethod_DescriptionCaptionLbl = 'Shipment Method';
        Line_DimensionsCaptionLbl = 'Line Dimensions';
    }

    trigger OnPreReport()
    begin
        //draught services
        CompanyInformation.Get('');
        CompanyInformation.CalcFields(Picture);
    end;

    local procedure SetItemCategoryToPrint()
    var
        ItemCategory: Record "Item Category";
    begin
        if ItemCategory.get(ItemDetail."Item Category Code") then begin
            if ItemCategory."Parent Category" = '' then
                ItemCategoryToPrint := ItemCategory.Code
            else
                ItemCategoryToPrint := ItemCategory."Parent Category";
            ProductGroupToPrint := ItemCategory.Code;
        end else begin
            ItemCategoryToPrint := ItemDetail."Item Category Code";
            //ProductGroupToPrint := ItemDetail."Product Group Code";
        end;
    end;

    var
        Text000: Label 'COPY';
        Text001: Label 'Transfer Order %1';
        Text002: Label 'Page %1';
        ShipmentMethod: Record "Shipment Method";
        DimSetEntry1: Record "Dimension Set Entry";
        DimSetEntry2: Record "Dimension Set Entry";
        FormatAddr: Codeunit "Format Address";
        TransferFromAddr: array[8] of Text[50];
        TransferToAddr: array[8] of Text[50];
        NoOfCopies: Integer;
        NoOfLoops: Integer;
        CopyText: Text[30];
        DimText: Text[120];
        OldDimText: Text[120];
        ShowInternalInfo: Boolean;
        Continue: Boolean;
        CompanyInformation: Record "Company Information";
        ItemDetail: Record Item;
        ItemCategory: Record "Item Category";
        ItemCategoryToPrint: Text[30];
        ProductGroupToPrint: Text[30];
        Description2ToPrint: Text[50];
        Transfer_Header_ID: Integer;
        CopyLoop_ID: Integer;
        PageLoop_ID: Integer;
        DimensionLoop1_ID: Integer;
        Transfer_Line_ID: Integer;
        DimensionLoop2_ID: Integer;
}

