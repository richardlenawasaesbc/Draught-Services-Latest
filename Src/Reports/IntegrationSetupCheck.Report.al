report 70017 "QIX Integration Setup Check."
{
    // QIX01.01.01 02/06/15 1CF_MBE Upgrade to NAV2015
    //                             Integer - OnPreDataItem()
    //                               CurrReport.QUIT function commented - works differently in NAV2015
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/IntegrationSetupCheck.rdlc';

    Caption = 'Integration Setup Checklist';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem("Integration Setup"; "QIX Integration Setup")
        {
            DataItemTableView = SORTING("Primary Key");
            column(Integration_Setup_ID; Integration_Setup_ID)
            {
            }
            column(Integration_Setup_ID2; 'DI')
            {
            }
            column(Integration_Setup__Server_Name_; "Server Name")
            {
                IncludeCaption = true;
            }
            column(Integration_Setup__Database_Name_; "Database Name")
            {
                IncludeCaption = true;
            }
            column(Integration_Setup__User_ID_; "User ID")
            {
                IncludeCaption = true;
            }
            column(Integration_Setup_Password; Password)
            {
                IncludeCaption = true;
            }
            column(Integration_Setup__Salesperson_Mask_; "Salesperson Mask")
            {
                IncludeCaption = true;
            }
            column(Integration_Setup__Remit_to_; "Remit-to")
            {
                IncludeCaption = true;
            }
            column(Integration_Setup__Item_Jnl__Template_; "Item Jnl. Template")
            {
                IncludeCaption = true;
            }
            column(Integration_Setup__Item_Jnl__Batch_; "Item Jnl. Batch")
            {
                IncludeCaption = true;
            }
            column(Integration_Setup__Internal_Supplier_Code_; "Internal Supplier Code")
            {
                IncludeCaption = true;
            }
            column(Integration_Setup__External_Supplier_Code_; "External Supplier Code")
            {
                IncludeCaption = true;
            }
            column(Integration_Setup__Main_Warehouse_; "Main Warehouse")
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                Integration_Setup_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Integration_Setup_ID);
            end;
        }
        dataitem("BelTek Payment Terms Mapping"; "QIX BelTek Payment Terms Map.")
        {
            DataItemTableView = SORTING("Payment Terms Code");
            column(BelTek_Payment_Terms_Mapping_ID; BelTek_Payment_Terms_Mapping_ID)
            {
            }
            column(BelTek_Payment_Terms_Mapping_ID2; 'DI')
            {
            }
            column(BelTek_Payment_Terms_Mapping__Route_Administrator_Terms_Code_; "Route Administrator Terms Code")
            {
                IncludeCaption = true;
            }
            column(BelTek_Payment_Terms_Mapping__Payment_Terms_Code_; "Payment Terms Code")
            {
                IncludeCaption = true;
            }
            column(BelTek_Payment_Terms_Mapping_Description; Description)
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                BelTek_Payment_Terms_Mapping_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(BelTek_Payment_Terms_Mapping_ID);
            end;
        }
        dataitem("BelTek Tax Code Mapping"; "QIX BelTek Tax Code Mapping")
        {
            column(BelTek_Tax_Code_Mapping_ID; BelTek_Tax_Code_Mapping_ID)
            {
            }
            column(BelTek_Tax_Code_Mapping_ID2; 'DI')
            {
            }
            column(RouteAdministratorTaxCode_BelTekTaxCodeMapping; "BelTek Tax Code Mapping"."Route Administrator Tax Code")
            {
                IncludeCaption = true;
            }
            column(TaxAreaCode_BelTekTaxCodeMapping; "BelTek Tax Code Mapping"."Tax Area Code")
            {
                IncludeCaption = true;
            }
            column(Description_BelTekTaxCodeMapping; "BelTek Tax Code Mapping".Description)
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                BelTek_Tax_Code_Mapping_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(BelTek_Tax_Code_Mapping_ID);
            end;
        }
        dataitem("BelTek UOM Mapping"; "QIX BelTek UOM Mapping")
        {
            DataItemTableView = SORTING("Unit of Measure Code");
            column(BelTek_UOM_Mapping_ID; BelTek_UOM_Mapping_ID)
            {
            }
            column(BelTek_UOM_Mapping_ID2; 'DI')
            {
            }
            column(BelTek_UOM_Mapping__Unit_of_Measure_Code_; "Unit of Measure Code")
            {
                IncludeCaption = true;
            }
            column(BelTek_UOM_Mapping__Route_Administrator_UOM_Code_; "Route Administrator UOM Code")
            {
                IncludeCaption = true;
            }
            column(BelTek_UOM_Mapping_Description; Description)
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                BelTek_UOM_Mapping_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(BelTek_UOM_Mapping_ID);
            end;
        }
        dataitem("BelTek Location Mapping"; "QIX BelTek Location Mapping")
        {
            DataItemTableView = SORTING("Location Code");
            column(BelTek_Location_Mapping_ID; BelTek_Location_Mapping_ID)
            {
            }
            column(BelTek_Location_Mapping_ID2; 'DI')
            {
            }
            column(BelTek_Location_Mapping__Location_Code_; "Location Code")
            {
                IncludeCaption = true;
            }
            column(BelTek_Location_Mapping__Route_Administrator_Loc__Code_; "Route Administrator Loc. Code")
            {
                IncludeCaption = true;
            }
            column(BelTek_Location_Mapping_Name; Name)
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                BelTek_Location_Mapping_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(BelTek_Location_Mapping_ID);
            end;
        }
        dataitem("BelTek Salesperson Mapping"; "QIX BelTek Salesperson Mapping")
        {
            DataItemTableView = SORTING("Salesperson Code");
            column(BelTek_Salesperson_Mapping_ID; BelTek_Salesperson_Mapping_ID)
            {
            }
            column(BelTek_Salesperson_Mapping_ID2; 'DI')
            {
            }
            column(BelTek_Salesperson_Mapping__Salesperson_Code_; "Salesperson Code")
            {
                IncludeCaption = true;
            }
            column(BelTek_Salesperson_Mapping__Route_Admin__Salesperson_Code_; "Route Admin. Salesperson Code")
            {
                IncludeCaption = true;
            }
            column(BelTek_Salesperson_Mapping_Name; Name)
            {
                IncludeCaption = true;
            }
            column(BelTek_Salesperson_Mapping__Route_Admin__Branch_Code_; "Route Admin. Branch Code")
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                BelTek_Salesperson_Mapping_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(BelTek_Salesperson_Mapping_ID);
            end;
        }
        dataitem("Beltek Category Code Mapping"; "QIX Beltek Category Code Map.")
        {
            DataItemTableView = SORTING(Type, "Category Code");
            column(Beltek_Category_Code_Mapping_ID; Beltek_Category_Code_Mapping_ID)
            {
            }
            column(Beltek_Category_Code_Mapping_ID2; 'DI')
            {
            }
            column(Beltek_Category_Code_Mapping_Type; Type)
            {
                IncludeCaption = true;
            }
            column(Beltek_Category_Code_Mapping__Category_Code_; "Category Code")
            {
                IncludeCaption = true;
            }
            column(Beltek_Category_Code_Mapping__Route_Admin__Category_Code_; "Route Admin. Category Code")
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                Beltek_Category_Code_Mapping_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Beltek_Category_Code_Mapping_ID);
            end;
        }
        dataitem("Beltek Price Schedule Mapping"; "QIX Beltek Price Sched. Map.")
        {
            DataItemTableView = SORTING(Type, "Price Group");
            column(Beltek_Price_Schedule_Mapping_ID; Beltek_Price_Schedule_Mapping_ID)
            {
            }
            column(Beltek_Price_Schedule_Mapping_ID2; 'DI')
            {
            }
            column(Beltek_Price_Schedule_Mapping_Type; Type)
            {
                IncludeCaption = true;
            }
            column(Beltek_Price_Schedule_Mapping__Price_Group_; "Price Group")
            {
                IncludeCaption = true;
            }
            column(Beltek_Price_Schedule_Mapping__Route_Admin__Price_Schedule_; "Route Admin. Price Schedule")
            {
                IncludeCaption = true;
            }
            column(Beltek_Price_Schedule_Mapping_Description; Description)
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                Beltek_Price_Schedule_Mapping_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Beltek_Price_Schedule_Mapping_ID);
            end;
        }
        dataitem("Beltek Resource Mapping"; "QIX Beltek Resource Mapping")
        {
            DataItemTableView = SORTING("Resource Code", "Alt. Resource Code");
            column(Beltek_Resource_Mapping_ID; Beltek_Resource_Mapping_ID)
            {
            }
            column(Beltek_Resource_Mapping_ID2; 'DI')
            {
            }
            column(Beltek_Resource_Mapping__Resource_Code_; "Resource Code")
            {
                IncludeCaption = true;
            }
            column(Beltek_Resource_Mapping__Alt__Resource_Code_; "Alt. Resource Code")
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                Beltek_Resource_Mapping_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Beltek_Resource_Mapping_ID);
            end;
        }
        dataitem("Integer"; "Integer")
        {
            DataItemTableView = SORTING(Number);
            column(Integer_ID; Integer_ID)
            {
            }
            column(Integer_ID2; 'DI')
            {
            }
            column(grecTempCommentLine_Comment; grecTempCommentLine.Comment)
            {
            }

            trigger OnAfterGetRecord()
            begin
                Integer_ID += 1;
                gintOnLineNumber += 1;

                with grecTempCommentLine do begin
                    if gintOnLineNumber = 1 then
                        Find('-')
                    else
                        Next;
                end;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Integer_ID);
                //See if there are any empty setup tables
                grecTempCommentLine.DeleteAll;
                gintLineNo := 0;
                gintOnLineNumber := 0;

                if grecIntegrationSetup.IsEmpty then begin
                    gintLineNo += 1;
                    grecTempCommentLine."Line No." := gintLineNo;
                    grecTempCommentLine.Comment := grecIntegrationSetup.TableCaption + ' ' + gtxtText001;
                    grecTempCommentLine.Insert;
                end;
                if grecPaymentMapping.IsEmpty then begin
                    gintLineNo += 1;
                    grecTempCommentLine."Line No." := gintLineNo;
                    grecTempCommentLine.Comment := grecPaymentMapping.TableCaption + ' ' + gtxtText001;
                    grecTempCommentLine.Insert;
                end;
                if grecTaxCodeMapping.IsEmpty then begin
                    gintLineNo += 1;
                    grecTempCommentLine."Line No." := gintLineNo;
                    grecTempCommentLine.Comment := grecTaxCodeMapping.TableCaption + ' ' + gtxtText001;
                    grecTempCommentLine.Insert;
                end;
                if grecUOMMapping.IsEmpty then begin
                    gintLineNo += 1;
                    grecTempCommentLine."Line No." := gintLineNo;
                    grecTempCommentLine.Comment := grecUOMMapping.TableCaption + ' ' + gtxtText001;
                    grecTempCommentLine.Insert;
                end;
                if grecLocationMapping.IsEmpty then begin
                    gintLineNo += 1;
                    grecTempCommentLine."Line No." := gintLineNo;
                    grecTempCommentLine.Comment := grecLocationMapping.TableCaption + ' ' + gtxtText001;
                    grecTempCommentLine.Insert;
                end;
                if grecSalespersonMapping.IsEmpty then begin
                    gintLineNo += 1;
                    grecTempCommentLine."Line No." := gintLineNo;
                    grecTempCommentLine.Comment := grecSalespersonMapping.TableCaption + ' ' + gtxtText001;
                    grecTempCommentLine.Insert;
                end;
                if grecCatCodeMapping.IsEmpty then begin
                    gintLineNo += 1;
                    grecTempCommentLine."Line No." := gintLineNo;
                    grecTempCommentLine.Comment := grecCatCodeMapping.TableCaption + ' ' + gtxtText001;
                    grecTempCommentLine.Insert;
                end;
                if grecPriceMapping.IsEmpty then begin
                    gintLineNo += 1;
                    grecTempCommentLine."Line No." := gintLineNo;
                    grecTempCommentLine.Comment := grecPriceMapping.TableCaption + ' ' + gtxtText001;
                    grecTempCommentLine.Insert;
                end;
                if grecResourceMapping.IsEmpty then begin
                    gintLineNo += 1;
                    grecTempCommentLine."Line No." := gintLineNo;
                    grecTempCommentLine.Comment := grecResourceMapping.TableCaption + ' ' + gtxtText001;
                    grecTempCommentLine.Insert;
                end;

                //>> QIX01.01.01_MBE Start
                //IF grecTempCommentLine.COUNT = 0 THEN
                //CurrReport.QUIT
                //ELSE
                //<< QIX01.01.01_MBE End
                SetRange(Number, 1, grecTempCommentLine.Count);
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
        Integration_SetupCaptionLbl = 'Integration Setup';
        Payment_Terms_MappingCaptionLbl = 'Payment Terms Mapping';
        Payment_Terms_MappingCaption_Control1102631035Lbl = 'Payment Terms Mapping';
        Location_Code_MappingCaptionLbl = 'Location Code Mapping';
        Salesperson_MappingCaptionLbl = 'Salesperson Mapping';
        Category_Code_MappingCaptionLbl = 'Category Code Mapping';
        Price_Schedule_MappingCaptionLbl = 'Price Schedule Mapping';
        Resource_MappingCaptionLbl = 'Resource Mapping';
        Possible_ErrorsCaptionLbl = 'Possible Errors';
        TaxCode_MappingCaptionLbl = 'Tax Code Mapping';
    }

    var
        grecTempCommentLine: Record "Sales Comment Line" temporary;
        grecIntegrationSetup: Record "QIX Integration Setup";
        grecPaymentMapping: Record "QIX BelTek Payment Terms Map.";
        grecTaxCodeMapping: Record "QIX BelTek Tax Code Mapping";
        grecUOMMapping: Record "QIX BelTek UOM Mapping";
        grecLocationMapping: Record "QIX BelTek Location Mapping";
        grecSalespersonMapping: Record "QIX BelTek Salesperson Mapping";
        grecCatCodeMapping: Record "QIX Beltek Category Code Map.";
        grecPriceMapping: Record "QIX Beltek Price Sched. Map.";
        grecResourceMapping: Record "QIX Beltek Resource Mapping";
        gintLineNo: Integer;
        gtxtText001: Label 'is empty.';
        gintOnLineNumber: Integer;
        Integration_Setup_ID: Integer;
        BelTek_Payment_Terms_Mapping_ID: Integer;
        BelTek_Tax_Code_Mapping_ID: Integer;
        BelTek_UOM_Mapping_ID: Integer;
        BelTek_Location_Mapping_ID: Integer;
        BelTek_Salesperson_Mapping_ID: Integer;
        Beltek_Category_Code_Mapping_ID: Integer;
        Beltek_Price_Schedule_Mapping_ID: Integer;
        Beltek_Resource_Mapping_ID: Integer;
        Integer_ID: Integer;
}

