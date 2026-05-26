report 50046 "QIX Picking List by Order DS"
{
    // QIX01.01.01 28/05/15 1CF_MBE Upgrade to NAV2015
    //                              Added NoOfCopies functionality
    //                                 CopyNo - OnPreDataItem()
    //                                 Added Main List

    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/PickingListbyOrderDS.rdlc';

    Caption = 'Picking List by Order DS';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem(Location; Location)
        {
            DataItemTableView = SORTING(Code);

            trigger OnAfterGetRecord()
            begin
                TempLocation := Location;
                TempLocation.Insert;
            end;

            trigger OnPreDataItem()
            begin
                TempLocation.Code := '';
                TempLocation.Name := Text000;
                TempLocation.Insert;
                if not ReadPermission then
                    CurrReport.Break;
            end;
        }
        dataitem("Sales Header"; "Sales Header")
        {
            DataItemTableView = SORTING("Document Type", "No.") WHERE("Document Type" = CONST(Order));
            PrintOnlyIfDetail = true;
            RequestFilterFields = "No.", "Sell-to Customer No.";
            column(Sales_Header_ID; Sales_Header_ID)
            {
            }
            column(No_SalesHeader; "No.")
            {
            }
            column(DocumentType_SalesHeader; "Sales Header"."Document Type")
            {
            }
            column(Sales_Header_Document_Type; "Document Type")
            {
            }
            column(Sales_Header_No_; "No.")
            {
            }
            dataitem(LocationLoop; "Integer")
            {
                DataItemTableView = SORTING(Number);
                column(LocationLoop_ID; LocationLoop_ID)
                {
                }
                dataitem(CopyNo; "Integer")
                {
                    DataItemTableView = SORTING(Number);
                    column(CopyNo_ID; CopyNo_ID)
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
                        column(Sales_Header___No__; "Sales Header"."No.")
                        {
                        }
                        column(TempLocation_Code; TempLocation.Code)
                        {
                        }
                        column(Sales_Header___Order_Date_Caption; Sales_Header___Order_Date_CaptionLbl)
                        {
                        }
                        column(myCopyNo; CopyNo.Number)
                        {
                        }
                        column(LocationLoop_Number; LocationLoop.Number)
                        {
                        }
                        column(Sales_Header___Order_Date_; Format("Sales Header"."Order Date"))
                        {
                        }
                        column(Sales_Header___Sell_to_Customer_No__; "Sales Header"."Sell-to Customer No.")
                        {
                        }
                        column(SalesPurchPerson_Name; SalesPurchPerson.Name)
                        {
                        }
                        column(ShipToAddress_1_; ShipToAddress[1])
                        {
                        }
                        column(ShipToAddress_2_; ShipToAddress[2])
                        {
                        }
                        column(ShipToAddress_3_; ShipToAddress[3])
                        {
                        }
                        column(ShipToAddress_4_; ShipToAddress[4])
                        {
                        }
                        column(ShipToAddress_5_; ShipToAddress[5])
                        {
                        }
                        column(ShipToAddress_6_; ShipToAddress[6])
                        {
                        }
                        column(ShipToAddress_7_; ShipToAddress[7])
                        {
                        }
                        column(Sales_Header___Shipment_Date_; Format("Sales Header"."Shipment Date"))
                        {
                        }
                        column(Address_1_; Address[1])
                        {
                        }
                        column(Address_2_; Address[2])
                        {
                        }
                        column(Address_3_; Address[3])
                        {
                        }
                        column(Address_4_; Address[4])
                        {
                        }
                        column(Address_5_; Address[5])
                        {
                        }
                        column(Address_6_; Address[6])
                        {
                        }
                        column(Address_7_; Address[7])
                        {
                        }
                        column(ShipmentMethod_Description; ShipmentMethod.Description)
                        {
                        }
                        column(PaymentTerms_Description; PaymentTerms.Description)
                        {
                        }
                        column(CompanyInformation_Picture; CompanyInformation.Picture)
                        {
                        }
                        column(OutputNo; OutPutNo)
                        {
                        }
                        dataitem("Sales Line"; "Sales Line")
                        {
                            DataItemLink = "Document Type" = FIELD("Document Type"), "Document No." = FIELD("No.");
                            DataItemLinkReference = "Sales Header";
                            DataItemTableView = SORTING("Document Type", "Document No.", "Line No.") WHERE(Type = CONST(Item), "Outstanding Quantity" = FILTER(<> 0));
                            RequestFilterFields = "Shipment Date";
                            column(Sales_Line_ID; Sales_Line_ID)
                            {
                            }
                            column(Item__Shelf_No__; Item."Shelf No.")
                            {
                            }
                            column(Sales_Line__No__; "No.")
                            {
                            }
                            column(Sales_Line__Unit_of_Measure_; "Unit of Measure")
                            {
                                IncludeCaption = true;
                            }
                            column(Sales_Line_Quantity; Quantity)
                            {
                                DecimalPlaces = 2 : 5;
                            }
                            column(Sales_Line__Quantity_Shipped_; "Quantity Shipped")
                            {
                                DecimalPlaces = 2 : 5;
                                IncludeCaption = true;
                            }
                            column(Sales_Line__Outstanding_Quantity_; "Outstanding Quantity")
                            {
                                DecimalPlaces = 2 : 5;
                            }
                            column(Sales_Line_Description; Description)
                            {
                            }
                            column(EmptyString; '')
                            {
                            }
                            column(Sales_Line__Variant_Code_; "Variant Code")
                            {
                            }
                            column(AnySerialNos; AnySerialNos)
                            {
                            }
                            dataitem("Tracking Specification"; "Tracking Specification")
                            {
                                DataItemLink = "Source ID" = FIELD("Document No."), "Source Ref. No." = FIELD("Line No.");
                                DataItemTableView = SORTING("Source ID", "Source Type", "Source Subtype", "Source Batch Name", "Source Prod. Order Line", "Source Ref. No.") WHERE("Source Type" = CONST(37), "Source Subtype" = CONST("1"));
                                column(Tracking_Specification__Serial_No__; "Serial No.")
                                {
                                }
                                column(Tracking_Specification_Entry_No_; "Entry No.")
                                {
                                }
                                column(Tracking_Specification_Source_ID; "Source ID")
                                {
                                }
                                column(Tracking_Specification_Source_Ref__No_; "Source Ref. No.")
                                {
                                }
                                column(Tracking_Specification__Serial_No__Caption; FieldCaption("Serial No."))
                                {
                                }

                                trigger OnAfterGetRecord()
                                begin
                                    if "Serial No." = '' then
                                        "Serial No." := "Lot No.";
                                end;
                            }

                            trigger OnAfterGetRecord()
                            begin
                                Sales_Line_ID += 1;
                                Item.Get("No.");
                                if Item."Item Tracking Code" <> '' then
                                    with TrackSpec2 do begin
                                        SetCurrentKey(
                                          "Source ID", "Source Type", "Source Subtype", "Source Batch Name", "Source Prod. Order Line", "Source Ref. No.");
                                        SetRange("Source Type", DATABASE::"Sales Line");
                                        SetRange("Source Subtype", "Sales Line"."Document Type");
                                        SetRange("Source ID", "Sales Line"."Document No.");
                                        SetRange("Source Ref. No.", "Sales Line"."Line No.");
                                        AnySerialNos := FindFirst;
                                    end
                                else
                                    AnySerialNos := false;
                            end;

                            trigger OnPreDataItem()
                            begin
                                Clear(Sales_Line_ID);
                                SetRange("Location Code", TempLocation.Code);
                            end;
                        }
                        dataitem("Sales Comment Line"; "Sales Comment Line")
                        {
                            DataItemLink = "No." = FIELD("No.");
                            DataItemLinkReference = "Sales Header";
                            DataItemTableView = SORTING("Document Type", "No.", "Line No.") WHERE("Document Type" = CONST(Order), "Print On Pick Ticket" = CONST(true));
                            column(Sales_Comment_Line_ID; Sales_Comment_Line_ID)
                            {
                            }
                            column(Sales_Comment_Line_Comment; Comment)
                            {
                            }

                            trigger OnAfterGetRecord()
                            begin
                                Sales_Comment_Line_ID += 1;
                            end;

                            trigger OnPreDataItem()
                            begin
                                Clear(Sales_Comment_Line_ID);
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
                        CopyNo_ID += 1;
                    end;

                    trigger OnPreDataItem()
                    begin
                        Clear(CopyNo_ID);
                        SetRange(Number, 1, 1 + Abs(NoCopies));
                        //>> QIX01.01.01_MBE Start
                        OutPutNo := 1;

                        if Number > 1 then begin
                            OutPutNo += 1;
                        end;
                        //<< QIX01.01.01_MBE End
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    LocationLoop_ID += 1;
                    if Number = 1 then
                        TempLocation.Find('-')
                    else
                        TempLocation.Next;

                    if not AnySalesLinesThisLocation(TempLocation.Code) then
                        CurrReport.Skip;
                end;

                trigger OnPreDataItem()
                begin
                    Clear(LocationLoop_ID);
                    SetRange(Number, 1, TempLocation.Count);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Sales_Header_ID += 1;
                if "Salesperson Code" = '' then
                    Clear(SalesPurchPerson)
                else
                    SalesPurchPerson.Get("Salesperson Code");

                if "Shipment Method Code" = '' then
                    Clear(ShipmentMethod)
                else
                    ShipmentMethod.Get("Shipment Method Code");

                if "Payment Terms Code" = '' then
                    Clear(PaymentTerms)
                else
                    PaymentTerms.Get("Payment Terms Code");

                FormatAddress.SalesHeaderBillTo(Address, "Sales Header");
                FormatAddress.SalesHeaderShipTo(ShipToAddress, ShipToAddress, "Sales Header");
                PrintFooter := false;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Sales_Header_ID);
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
                    field(NoCopies; NoCopies)
                    {
                        Caption = 'Number of Copies';
                        MaxValue = 9;
                        MinValue = 0;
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
        EmptyStringCaptionLbl = 'Picked';
        Sales_Header___Order_Date_CaptionLbl = 'Order Date:';
        Sales_Header___No__CaptionLbl = 'Order Number:';
        CurrReport_PAGENOCaptionLbl = 'Page:';
        Sales_Line__Outstanding_Quantity_CaptionLbl = 'Back Ordered';
        Sales_Header___Sell_to_Customer_No__CaptionLbl = 'Customer No:';
        Sales_Header___Shipment_Date_CaptionLbl = 'Shipment Date:';
        SalesPurchPerson_NameCaptionLbl = 'Salesperson:';
        Sales_Line_QuantityCaptionLbl = 'Quantity Ordered';
        Ship_To_CaptionLbl = 'Ship To:';
        Picking_List_by_OrderCaptionLbl = 'Picking List by Order';
        Sales_Line__No__CaptionLbl = 'Item No.';
        ShipmentMethod_DescriptionCaptionLbl = 'Ship Via:';
        PaymentTerms_DescriptionCaptionLbl = 'Terms:';
        Item__Shelf_No__CaptionLbl = 'Shelf/Bin No.';
        TempLocation_CodeCaptionLbl = 'Location:';
        Sold_To_CaptionLbl = 'Sold To:';
        Email__draught_thebeerstore_caCaptionLbl = 'Email: draught@thebeerstore.ca';
        TOLL_FREE__1_800_668_4718CaptionLbl = 'TOLL FREE: 1.800.668.4718';
        PHONE__905_829_9015__FAX__905_829_9054CaptionLbl = 'PHONE: 905 829-9015  FAX: 905 829-9054';
        GST_REGISTRATION_NO__R120989330CaptionLbl = 'GST REGISTRATION NO. R120989330';
    }

    trigger OnPreReport()
    begin
        CompanyInformation.CalcFields(Picture);
    end;

    var
        ShipmentMethod: Record "Shipment Method";
        PaymentTerms: Record "Payment Terms";
        Item: Record Item;
        SalesPurchPerson: Record "Salesperson/Purchaser";
        TempLocation: Record Location temporary;
        FormatAddress: Codeunit "Format Address";
        TrackSpec2: Record "Tracking Specification";
        Address: array[8] of Text[50];
        ShipToAddress: array[8] of Text[50];
        SerialNoText: Text[30];
        PrintFooter: Boolean;
        AnySerialNos: Boolean;
        NoCopies: Integer;
        Text000: Label 'No Location Code';
        CompanyInformation: Record "Company Information";
        Sales_Header_ID: Integer;
        LocationLoop_ID: Integer;
        CopyNo_ID: Integer;
        PageLoop_ID: Integer;
        Sales_Line_ID: Integer;
        Item_Tracking_Line_ID: Integer;
        Sales_Comment_Line_ID: Integer;
        OutPutNo: Integer;
        Sales_Header___Order_Date_CaptionLbl: Label 'Order Date:';
        Sales_Header___No__CaptionLbl: Label 'Order Number:';

    procedure AnySalesLinesThisLocation(LocationCode: Code[10]): Boolean
    var
        SalesLine2: Record "Sales Line";
    begin
        with SalesLine2 do begin
            SetCurrentKey(Type, "No.", "Variant Code", "Drop Shipment", "Location Code", "Document Type");
            SetRange("Document Type", "Sales Header"."Document Type");
            SetRange("Document No.", "Sales Header"."No.");
            SetRange("Location Code", LocationCode);
            SetRange(Type, Type::Item);
            exit(FindFirst);
        end;
    end;
}

