import re
from pathlib import Path

from docx import Document
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.shared import Inches, Pt, RGBColor
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from PIL import Image, ImageDraw, ImageFont


import utils.transport
import utils.session
ROOT = Path(__file__).resolve().parent
IMAGE_ROOT = ROOT / "manual_images"
WORKER_IMAGES = IMAGE_ROOT / "trabajador"
GREEN = (18, 128, 107)
DARK = (35, 54, 63)
MUTED = (86, 103, 113)
PALE = (242, 248, 245)
WHITE = (255, 255, 255)
FONT_REGULAR_PATH = r"C:\Windows\Fonts\arial.ttf"
FONT_BOLD_PATH = r"C:\Windows\Fonts\arialbd.ttf"


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(FONT_BOLD_PATH if bold else FONT_REGULAR_PATH, size)


def centered_text(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], text: str,
                  text_font: ImageFont.FreeTypeFont, fill: tuple[int, int, int]) -> None:
    left, top, right, bottom = box
    bounds = draw.multiline_textbbox((0, 0), text, font=text_font, spacing=7, align="center")
    width = bounds[2] - bounds[0]
    height = bounds[3] - bounds[1]
    draw.multiline_text(
        (left + (right - left - width) / 2, top + (bottom - top - height) / 2),
        text,
        font=text_font,
        fill=fill,
        spacing=7,
        align="center",
    )


def create_process_diagram(path: Path, title: str, subtitle: str, steps: list[str]) -> None:
    width, height = 1200, 430
    image = Image.new("RGB", (width, height), PALE)
    draw = ImageDraw.Draw(image)
    draw.text((48, 28), title, font=font(30, True), fill=DARK)
    draw.text((48, 76), subtitle, font=font(19), fill=MUTED)

    left_margin, right_margin, gap = 48, 48, 64
    card_width = (width - left_margin - right_margin - gap * (len(steps) - 1)) // len(steps)
    top, bottom = 150, 360
    for index, step in enumerate(steps):
        x1 = left_margin + index * (card_width + gap)
        x2 = x1 + card_width
        draw.rounded_rectangle((x1, top, x2, bottom), radius=20, fill=WHITE, outline=(183, 216, 203), width=3)
        badge_x, badge_y = x1 + 42, top + 42
        draw.ellipse((badge_x - 20, badge_y - 20, badge_x + 20, badge_y + 20), fill=GREEN)
        centered_text(draw, (badge_x - 20, badge_y - 20, badge_x + 20, badge_y + 20), str(index + 1), font(22, True), WHITE)
        centered_text(draw, (x1 + 20, top + 45, x2 - 20, bottom - 20), step, font(22, True), DARK)
        if index < len(steps) - 1:
            start_x = x2 + 8
            end_x = x2 + gap - 8
            mid_y = (top + bottom) // 2
            draw.line((start_x, mid_y, end_x, mid_y), fill=GREEN, width=6)
            draw.polygon(
                [(end_x, mid_y), (end_x - 14, mid_y - 10), (end_x - 14, mid_y + 10)],
                fill=GREEN,
            )
    image.save(path, optimize=True)


def prepare_worker_images() -> None:
    WORKER_IMAGES.mkdir(parents=True, exist_ok=True)
    create_process_diagram(
        WORKER_IMAGES / "seguimiento-gps.png",
        "Seguimiento del recorrido",
        "La transmisión se mantiene mientras la pantalla de seguimiento está abierta.",
        [
            "Inicia el recorrido\ncon GPS activo",
            "Mantén la pantalla\ny la conexión abiertas",
            "Verifica los puntos\nque recibe el servidor",
        ],
    )
    create_process_diagram(
        WORKER_IMAGES / "cierre-historial.png",
        "Cierre y comprobación",
        "No cierres la aplicación hasta confirmar que el servicio terminó.",
        [
            "Pulsa Finalizar\nal concluir el servicio",
            "Espera el mensaje\nde confirmación",
            "Comprueba el estado\nen Historial",
        ],
    )


def shade_cell(cell, color: tuple[int, int, int]) -> None:
    properties = cell._tc.get_or_add_tcPr()
    shading = OxmlElement("w:shd")
    shading.set(qn("w:fill"), "%02X%02X%02X" % color)
    properties.append(shading)


def set_cell_text(cell, text: str, *, header: bool = False) -> None:
    cell.text = ""
    paragraph = cell.paragraphs[0]
    paragraph.paragraph_format.space_after = Pt(2)
    add_markdown_runs(paragraph, text, table=True)
    for run in paragraph.runs:
        run.font.size = Pt(8.5)
        if header:
            run.bold = True
            run.font.color.rgb = RGBColor(*WHITE)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER


def add_markdown_runs(paragraph, text: str, table: bool = False) -> None:
    pattern = re.compile(r"(\*\*.+?\*\*|`.+?`)")
    for part in pattern.split(text):
        if not part:
            continue
        if part.startswith("**") and part.endswith("**"):
            run = paragraph.add_run(part[2:-2])
            run.bold = True
        elif part.startswith("`") and part.endswith("`"):
            run = paragraph.add_run(part[1:-1])
            run.font.name = "Consolas"
            run.font.size = Pt(9 if not table else 8)
        else:
            paragraph.add_run(part)


def add_table(document: Document, lines: list[str]) -> None:
    rows = []
    for line in lines:
        cells = [cell.strip() for cell in line.strip().strip("|").split("|")]
        if all(re.fullmatch(r":?-{3,}:?", cell.replace(" ", "")) for cell in cells):
            continue
        rows.append(cells)
    if not rows:
        return
    column_count = max(len(row) for row in rows)
    table = document.add_table(rows=0, cols=column_count)
    table.style = "Table Grid"
    table.autofit = True
    for row_index, values in enumerate(rows):
        row = table.add_row()
        for column_index in range(column_count):
            value = values[column_index] if column_index < len(values) else ""
            cell = row.cells[column_index]
            set_cell_text(cell, value, header=(row_index == 0))
            if row_index == 0:
                shade_cell(cell, GREEN)
            elif row_index % 2 == 0:
                shade_cell(cell, (245, 248, 246))
    document.add_paragraph().paragraph_format.space_after = Pt(2)


def add_figure(document: Document, image_path: Path, caption: str, width: float = 6.0) -> None:
    if not image_path.is_file():
        return
    paragraph = document.add_paragraph()
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    paragraph.paragraph_format.space_before = Pt(6)
    paragraph.paragraph_format.space_after = Pt(2)
    paragraph.paragraph_format.keep_with_next = True
    paragraph.add_run().add_picture(str(image_path), width=Inches(width))

    caption_paragraph = document.add_paragraph()
    caption_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    caption_paragraph.paragraph_format.space_after = Pt(8)
    caption_paragraph.paragraph_format.keep_together = True
    run = caption_paragraph.add_run(caption)
    run.italic = True
    run.font.size = Pt(9)
    run.font.color.rgb = RGBColor(*MUTED)


def configure_document(document: Document, title: str) -> None:
    section = document.sections[0]
    section.top_margin = Inches(0.65)
    section.bottom_margin = Inches(0.65)
    section.left_margin = Inches(0.72)
    section.right_margin = Inches(0.72)

    normal = document.styles["Normal"]
    normal.font.name = "Arial"
    normal.font.size = Pt(10)
    normal.font.color.rgb = RGBColor(*DARK)
    normal.paragraph_format.space_after = Pt(5)
    normal.paragraph_format.line_spacing = 1.08

    for style_name, size in (("Heading 1", 16), ("Heading 2", 12)):
        style = document.styles[style_name]
        style.font.name = "Arial"
        style.font.size = Pt(size)
        style.font.bold = True
        style.font.color.rgb = RGBColor(*GREEN)
        style.paragraph_format.space_before = Pt(10)
        style.paragraph_format.space_after = Pt(5)
        style.paragraph_format.keep_with_next = True

    header = section.header.paragraphs[0]
    header.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    run = header.add_run("MUNIRUTA  |  MANUAL DE USUARIO")
    run.bold = True
    run.font.name = "Arial"
    run.font.size = Pt(8)
    run.font.color.rgb = RGBColor(*GREEN)

    footer = section.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
    footer.add_run(f"{title}  •  ")
    field = OxmlElement("w:fldSimple")
    field.set(qn("w:instr"), "PAGE")
    footer._p.append(field)
    for run in footer.runs:
        run.font.size = Pt(8)
        run.font.color.rgb = RGBColor(*MUTED)

    document.core_properties.title = title
    document.core_properties.subject = "Manual ilustrado de usuario de MuniRuta"
    document.core_properties.author = "MuniRuta"


def add_cover(document: Document, title: str, subtitle: str, image_path: Path,
              version: str) -> None:
    paragraph = document.add_paragraph()
    paragraph.paragraph_format.space_before = Pt(95)
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = paragraph.add_run("MUNIRUTA")
    run.bold = True
    run.font.name = "Arial"
    run.font.size = Pt(17)
    run.font.color.rgb = RGBColor(*GREEN)

    paragraph = document.add_paragraph()
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    paragraph.paragraph_format.space_before = Pt(12)
    paragraph.paragraph_format.space_after = Pt(5)
    run = paragraph.add_run(title)
    run.bold = True
    run.font.name = "Arial"
    run.font.size = Pt(26)
    run.font.color.rgb = RGBColor(*DARK)

    paragraph = document.add_paragraph()
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    paragraph.paragraph_format.space_after = Pt(6)
    run = paragraph.add_run(subtitle)
    run.font.size = Pt(13)
    run.font.color.rgb = RGBColor(*MUTED)

    paragraph = document.add_paragraph()
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    paragraph.paragraph_format.space_after = Pt(20)
    run = paragraph.add_run(version)
    run.font.size = Pt(10)
    run.font.color.rgb = RGBColor(*MUTED)

    add_figure(document, image_path, "Flujo principal de uso de la aplicación.", width=6.0)
    document.add_page_break()


def parse_manual(source_path: Path, output_path: Path, title: str, subtitle: str,
                 image_dir: Path, figure_map: dict[str, list[tuple[str, str]]],
                 cover_image: str) -> None:
    lines = source_path.read_text(encoding="utf-8").splitlines()
    document = Document()
    configure_document(document, title)
    version = next((line.replace("**", "") for line in lines if line.startswith("**Versión:**")), "Versión 1.0")
    add_cover(document, title, subtitle, image_dir / cover_image, version)

    index = 0
    while index < len(lines):
        line = lines[index].strip()
        if not line or line == "---" or line.startswith("# Manual de usuario:") or line.startswith("**Versión:**") or line.startswith("**Perfil") or line.startswith("**Aplicación:**"):
            index += 1
            continue
        if line.startswith("|"):
            table_lines = []
            while index < len(lines) and lines[index].strip().startswith("|"):
                table_lines.append(lines[index].strip())
                index += 1
            add_table(document, table_lines)
            continue
        if line.startswith("## "):
            heading = line[3:].strip()
            paragraph = document.add_paragraph(style="Heading 1")
            add_markdown_runs(paragraph, heading)
            for filename, caption in figure_map.get(heading, []):
                add_figure(document, image_dir / filename, caption)
            index += 1
            continue
        if line.startswith("### "):
            paragraph = document.add_paragraph(style="Heading 2")
            add_markdown_runs(paragraph, line[4:].strip())
            index += 1
            continue
        if line.startswith("- "):
            paragraph = document.add_paragraph(style="List Bullet")
            paragraph.paragraph_format.space_after = Pt(2)
            add_markdown_runs(paragraph, line[2:].strip())
            index += 1
            continue
        numbered = re.match(r"^(\d+)\.\s+(.*)$", line)
        if numbered:
            paragraph = document.add_paragraph()
            paragraph.paragraph_format.left_indent = Inches(0.22)
            paragraph.paragraph_format.first_line_indent = Inches(-0.22)
            paragraph.paragraph_format.space_after = Pt(3)
            number_run = paragraph.add_run(f"{numbered.group(1)}. ")
            number_run.bold = True
            add_markdown_runs(paragraph, numbered.group(2))
            index += 1
            continue
        paragraph = document.add_paragraph()
        add_markdown_runs(paragraph, line)
        index += 1

    document.save(output_path)


def main() -> None:
    prepare_worker_images()

    citizen_figures = {
        "Guía rápida de uso": [
            ("flujo-ciudadano.png", "Figura. El flujo resume las tareas más habituales de la cuenta ciudadana.")
        ],
        "3. Crear una cuenta": [
            ("seleccionar-zona.png", "Figura. Selecciona la zona mediante ubicación o lista y confirma antes de volver al registro."),
            ("lista-de-zonas.png", "Figura. La lista permite escoger manualmente una zona municipal.")
        ],
        "4. Iniciar sesión": [
            ("acceso.png", "Figura. Introduce el correo y la contraseña; desde esta pantalla también se inicia el registro ciudadano.")
        ],
        "5. Inicio: consultar programaciones": [
            ("programaciones.png", "Figura. En Inicio se consulta el mes, la fecha, el estado y el turno publicado."),
            ("selector-mes-1.png", "Figura. Abre el selector para escoger un mes disponible."),
            ("selector-mes-2.png", "Figura. Desplaza la lista para consultar meses posteriores.")
        ],
        "6. Ver el detalle de una programación": [
            ("detalle-programacion.png", "Figura. El detalle presenta los datos de la programación y el mapa de la zona.")
        ],
        "7. Seguir un recorrido activo": [
            ("detalle-recorrido.png", "Figura. El mapa muestra el trazo recibido y el estado del servicio; la ubicación del ciudadano es opcional.")
        ],
        "8. Historial y calificación": [
            ("historial.png", "Figura. El historial lista recorridos finalizados y las valoraciones registradas."),
            ("calificar-servicio.png", "Figura. Elige estrellas y, si quieres, escribe un comentario antes de enviar la valoración.")
        ],
        "9. Perfil, zona y cierre de sesión": [
            ("perfil-zona.png", "Figura. Desde Perfil puedes cambiar la zona asociada y cerrar la sesión."),
            ("seleccionar-zona.png", "Figura. Al cambiar de zona, revisa el mapa y confirma la selección.")
        ],
    }
    worker_figures = {
        "3. Iniciar sesión": [
            ("acceso-trabajador.png", "Figura. Ingresa con las credenciales de trabajador habilitadas por la municipalidad.")
        ],
        "4. Mi día": [
            ("mi-dia.png", "Figura. Comprueba la fecha y el servicio asignado antes de iniciar la jornada.")
        ],
        "5. Agenda y detalle del servicio": [
            ("agenda.png", "Figura. La agenda distingue el servicio de hoy de las próximas asignaciones."),
            ("detalle-servicio.png", "Figura. Confirma los datos del servicio y la unidad antes de continuar.")
        ],
        "6. Registrar la asistencia de la cuadrilla": [
            ("asistencia-confirmada.png", "Figura. La pantalla muestra el estado de asistencia de la cuadrilla; los nombres se omitieron."),
            ("worker-attendance-rule.png", "Figura. Registra la asistencia solo cuando todos los integrantes asignados estén presentes.")
        ],
        "8. Seguir el recorrido y registrar posiciones": [
            ("mapa-servicio.png", "Figura. La pestaña Recorrido muestra la zona y los servicios asociados a la unidad."),
            ("seguimiento-gps.png", "Figura. El envío GPS requiere mantener abierta la pantalla del recorrido y conservar conexión.")
        ],
        "9. Finalizar el recorrido": [
            ("cierre-historial.png", "Figura. Espera la confirmación y verifica el estado antes de salir de la aplicación.")
        ],
        "10. Consultar recorrido e historial": [
            ("historial-trabajador.png", "Figura. El historial presenta servicios finalizados y su duración."),
            ("detalle-recorrido-trabajador.png", "Figura. El detalle del recorrido permite revisar el trazo y los puntos GPS.")
        ],
    }

    parse_manual(
        ROOT / "MANUAL_CIUDADANO.md",
        ROOT / "Manual_Ciudadano_MuniRuta.docx",
        "Manual de usuario: Ciudadano",
        "Guía ilustrada para consultar y valorar los servicios de recolección",
        IMAGE_ROOT / "ciudadano",
        citizen_figures,
        "flujo-ciudadano.png",
    )
    parse_manual(
        ROOT / "MANUAL_TRABAJADOR.md",
        ROOT / "Manual_Trabajador_MuniRuta.docx",
        "Manual de usuario: Trabajador",
        "Guía ilustrada para operar la jornada y el recorrido",
        WORKER_IMAGES,
        worker_figures,
        "worker-workflow.png",
    )
    print("Generated both illustrated MuniRuta user manuals.")


if __name__ == "__main__":
    main()
