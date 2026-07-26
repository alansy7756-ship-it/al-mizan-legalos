import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter
from django.http import HttpResponse
import csv
import io

NAVY = '1A2A4A'
GOLD = 'D4AF37'
WHITE = 'FFFFFF'
LIGHT_GRAY = 'F0F2F5'

header_fill = PatternFill(start_color=NAVY, end_color=NAVY, fill_type='solid')
header_font = Font(name='Cairo', bold=True, color=WHITE, size=12)
gold_fill = PatternFill(start_color=GOLD, end_color=GOLD, fill_type='solid')
gold_font = Font(name='Cairo', bold=True, color=NAVY, size=14)
thin_border = Border(
    left=Side(style='thin', color='D0D0D0'),
    right=Side(style='thin', color='D0D0D0'),
    top=Side(style='thin', color='D0D0D0'),
    bottom=Side(style='thin', color='D0D0D0'),
)

def style_excel_workbook(wb, sheet, headers, rows, title='تقرير'):
    """Apply Mizan styling to an Excel worksheet"""
    sheet.merge_cells(start_row=1, start_column=1, end_row=1, end_column=len(headers))
    title_cell = sheet.cell(row=1, column=1, value=title)
    title_cell.font = gold_font
    title_cell.fill = gold_fill
    title_cell.alignment = Alignment(horizontal='center', vertical='center')
    sheet.row_dimensions[1].height = 40

    for col_idx, header in enumerate(headers, 1):
        cell = sheet.cell(row=2, column=col_idx, value=header)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = Alignment(horizontal='center', vertical='center')
        cell.border = thin_border
    sheet.row_dimensions[2].height = 30

    for row_idx, row in enumerate(rows, 3):
        for col_idx, value in enumerate(row, 1):
            cell = sheet.cell(row=row_idx, column=col_idx, value=value)
            cell.font = Font(name='Cairo', size=11)
            cell.alignment = Alignment(horizontal='center', vertical='center')
            cell.border = thin_border
            if row_idx % 2 == 0:
                cell.fill = PatternFill(start_color=LIGHT_GRAY, end_color=LIGHT_GRAY, fill_type='solid')

    for col_idx in range(1, len(headers) + 1):
        max_length = max(
            len(str(headers[col_idx - 1])),
            max((len(str(row[col_idx - 1])) for row in rows), default=0)
        )
        sheet.column_dimensions[get_column_letter(col_idx)].width = min(max_length + 4, 40)

    return wb


def export_invoices_excel(invoices):
    """Export invoices to Excel"""
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = 'الفواتير'

    headers = ['رقم الفاتورة', 'العميل', 'المبلغ', 'الحالة', 'تاريخ الاستحقاق', 'تاريخ الإنشاء']
    rows = []
    for inv in invoices:
        rows.append([
            inv.id,
            inv.client.name if hasattr(inv, 'client') and inv.client else '-',
            float(inv.amount),
            dict(inv.STATUS_CHOICES).get(inv.status, inv.status) if hasattr(inv, 'STATUS_CHOICES') else inv.status,
            inv.due_date.strftime('%Y-%m-%d') if inv.due_date else '-',
            inv.created_at.strftime('%Y-%m-%d') if inv.created_at else '-',
        ])

    style_excel_workbook(wb, ws, headers, rows, 'تقرير الفواتير - ميزان القانوني')

    response = HttpResponse(
        content_type='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
    )
    response['Content-Disposition'] = 'attachment; filename=invoices_report.xlsx'
    wb.save(response)
    return response


def export_cases_excel(cases):
    """Export cases to Excel"""
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = 'القضايا'

    headers = ['رقم القضية', 'الموكل', 'المحكمة', 'الموضوع', 'المرحلة', 'الحالة', 'تاريخ الرفع']
    rows = []
    for case in cases:
        rows.append([
            case.case_number,
            case.client.name if case.client else '-',
            case.court,
            case.title or '-',
            case.get_stage_display() if hasattr(case, 'get_stage_display') else case.stage,
            case.get_status_display() if hasattr(case, 'get_status_display') else case.status,
            case.created_at.strftime('%Y-%m-%d') if case.created_at else '-',
        ])

    style_excel_workbook(wb, ws, headers, rows, 'تقرير القضايا - ميزان القانوني')

    response = HttpResponse(
        content_type='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
    )
    response['Content-Disposition'] = 'attachment; filename=cases_report.xlsx'
    wb.save(response)
    return response


def export_clients_excel(clients):
    """Export clients to Excel"""
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = 'العملاء'

    headers = ['الاسم', 'رقم الهاتف', 'البريد', 'عدد القضايا', 'المدفوع', 'تاريخ التسجيل']
    rows = []
    for client in clients:
        rows.append([
            client.name,
            client.phone or '-',
            client.email or '-',
            client.cases_count if hasattr(client, 'cases_count') else 0,
            float(client.total_paid) if hasattr(client, 'total_paid') and client.total_paid else 0,
            client.created_at.strftime('%Y-%m-%d') if client.created_at else '-',
        ])

    style_excel_workbook(wb, ws, headers, rows, 'تقرير العملاء - ميزان القانوني')

    response = HttpResponse(
        content_type='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
    )
    response['Content-Disposition'] = 'attachment; filename=clients_report.xlsx'
    wb.save(response)
    return response


def export_to_csv(headers, rows, filename='export.csv'):
    """Generic CSV export"""
    response = HttpResponse(content_type='text/csv; charset=utf-8-sig')
    response['Content-Disposition'] = f'attachment; filename={filename}'
    response.write('\ufeff'.encode('utf-8-sig'))

    writer = csv.writer(response)
    writer.writerow(headers)
    for row in rows:
        writer.writerow(row)

    return response
