package servlet;

import dao.AppointmentDAO;
import model.Appointment;
import com.itextpdf.text.*;
import com.itextpdf.text.pdf.PdfWriter;
import com.itextpdf.text.pdf.draw.LineSeparator;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.OutputStream;

@WebServlet("/downloadSlip")
public class DownloadSlipServlet extends HttpServlet {
    private AppointmentDAO appointmentDAO;

    @Override
    public void init() {
        appointmentDAO = new AppointmentDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || (session.getAttribute("patient") == null && session.getAttribute("doctorId") == null)) {
            response.sendRedirect("login.jsp?error=Access+Denied.+Please+login.");
            return;
        }

        String apptIdParam = request.getParameter("appointmentId");
        if (apptIdParam == null || apptIdParam.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing Appointment ID");
            return;
        }

        try {
            int appointmentId = Integer.parseInt(apptIdParam);
            Appointment appt = appointmentDAO.getAppointmentById(appointmentId);

            if (appt == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Appointment not found.");
                return;
            }

            // IDOR Protection: Verify ownership
            model.Patient patient = (model.Patient) session.getAttribute("patient");
            Integer doctorId = (Integer) session.getAttribute("doctorId");

            boolean isPatientOwner = (patient != null && patient.getId() == appt.getPatientId());
            boolean isDoctorOwner = (doctorId != null && doctorId == appt.getDoctorId());

            if (!isPatientOwner && !isDoctorOwner) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: You are not authorized to view this appointment slip.");
                return;
            }

            response.setContentType("application/pdf");
            response.setHeader("Content-disposition", "attachment; filename=AppointmentSlip_" + appt.getId() + ".pdf");

            try (OutputStream out = response.getOutputStream()) {
                Document document = new Document(PageSize.A4, 45, 45, 45, 45);
                PdfWriter.getInstance(document, out);
                document.open();

                // Fonts
                Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 22, new BaseColor(79, 70, 229)); // Indigo
                Font subTitleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 14, BaseColor.DARK_GRAY);
                Font headerFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 11, BaseColor.BLACK);
                Font normalFont = FontFactory.getFont(FontFactory.HELVETICA, 10, BaseColor.BLACK);
                Font statusHeaderFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, new BaseColor(16, 185, 129)); // Emerald/Teal
                Font footerFont = FontFactory.getFont(FontFactory.HELVETICA_OBLIQUE, 9, BaseColor.LIGHT_GRAY);

                // Hospital Header
                Paragraph hospitalName = new Paragraph("HEALTHCARE PLUS HOSPITAL", titleFont);
                hospitalName.setAlignment(Element.ALIGN_CENTER);
                document.add(hospitalName);

                Paragraph hospitalAddress = new Paragraph("123 Wellness Blvd, Medical Center, Suite 500\nPhone: +1 (555) 019-2834 | Email: contact@healthcareplus.com", normalFont);
                hospitalAddress.setAlignment(Element.ALIGN_CENTER);
                document.add(hospitalAddress);
                
                document.add(new Paragraph("\n"));
                
                // Horizontal Separator
                LineSeparator line = new LineSeparator();
                line.setLineColor(new BaseColor(226, 232, 240)); // Slate-200
                line.setLineWidth(1.5f);
                document.add(new Chunk(line));
                
                document.add(new Paragraph("\n"));

                // PDF Type
                Paragraph docType = new Paragraph("APPOINTMENT CONFIRMATION SLIP", subTitleFont);
                docType.setAlignment(Element.ALIGN_CENTER);
                docType.setSpacingAfter(20f);
                document.add(docType);

                // Main Details Table for Clean Grid Alignment
                com.itextpdf.text.pdf.PdfPTable table = new com.itextpdf.text.pdf.PdfPTable(2);
                table.setWidthPercentage(100f);
                table.setSpacingBefore(10f);
                table.setSpacingAfter(25f);
                
                // Styles for cells
                com.itextpdf.text.pdf.PdfPCell leftCell;
                com.itextpdf.text.pdf.PdfPCell rightCell;

                // Appointment ID & Date of Booking
                leftCell = new com.itextpdf.text.pdf.PdfPCell(new Phrase("Appointment ID: " + appt.getId(), normalFont));
                leftCell.setBorder(Rectangle.NO_BORDER);
                leftCell.setPaddingBottom(10f);
                table.addCell(leftCell);

                rightCell = new com.itextpdf.text.pdf.PdfPCell(new Phrase("Scheduled Date: " + appt.getDate(), normalFont));
                rightCell.setBorder(Rectangle.NO_BORDER);
                rightCell.setPaddingBottom(10f);
                rightCell.setHorizontalAlignment(Element.ALIGN_RIGHT);
                table.addCell(rightCell);

                // Patient Details
                leftCell = new com.itextpdf.text.pdf.PdfPCell(new Phrase("PATIENT DETAILS", headerFont));
                leftCell.setBorder(Rectangle.NO_BORDER);
                leftCell.setPaddingBottom(5f);
                table.addCell(leftCell);

                rightCell = new com.itextpdf.text.pdf.PdfPCell(new Phrase("CONSULTANT DETAILS", headerFont));
                rightCell.setBorder(Rectangle.NO_BORDER);
                rightCell.setPaddingBottom(5f);
                rightCell.setHorizontalAlignment(Element.ALIGN_RIGHT);
                table.addCell(rightCell);

                leftCell = new com.itextpdf.text.pdf.PdfPCell(new Phrase("Name: " + appt.getPatientName() + "\nAge: " + appt.getPatientAge() + " | Gender: " + appt.getPatientGender() + "\nEmail: " + appt.getPatientEmail(), normalFont));
                leftCell.setBorder(Rectangle.NO_BORDER);
                leftCell.setPaddingBottom(15f);
                table.addCell(leftCell);

                rightCell = new com.itextpdf.text.pdf.PdfPCell(new Phrase("Doctor: Dr. " + appt.getDoctorName() + "\nSpecialization: " + appt.getDoctorSpecialization() + "\nScheduled Time: " + appt.getTime(), normalFont));
                rightCell.setBorder(Rectangle.NO_BORDER);
                rightCell.setPaddingBottom(15f);
                rightCell.setHorizontalAlignment(Element.ALIGN_RIGHT);
                table.addCell(rightCell);

                // Current Status Cell
                leftCell = new com.itextpdf.text.pdf.PdfPCell(new Phrase("Current Booking Status: ", headerFont));
                leftCell.setBorder(Rectangle.NO_BORDER);
                leftCell.setPaddingBottom(10f);
                table.addCell(leftCell);

                BaseColor statusColor = new BaseColor(79, 70, 229); // Default Indigo
                if ("Completed".equals(appt.getStatus())) {
                    statusColor = new BaseColor(16, 185, 129); // Emerald
                } else if ("Cancelled".equals(appt.getStatus())) {
                    statusColor = new BaseColor(239, 68, 68); // Red
                } else if ("Incomplete".equals(appt.getStatus())) {
                    statusColor = new BaseColor(245, 158, 11); // Orange
                }
                
                Font statusFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, statusColor);
                rightCell = new com.itextpdf.text.pdf.PdfPCell(new Phrase(appt.getStatus().toUpperCase(), statusFont));
                rightCell.setBorder(Rectangle.NO_BORDER);
                rightCell.setPaddingBottom(10f);
                rightCell.setHorizontalAlignment(Element.ALIGN_RIGHT);
                table.addCell(rightCell);

                document.add(table);
                document.add(new Chunk(line));
                document.add(new Paragraph("\n"));

                // Information Paragraph
                Paragraph info = new Paragraph("Important Guidelines for Patients:\n" +
                        "1. Please report to the consultation room 15 minutes prior to the scheduled slot.\n" +
                        "2. Present a soft/hard copy of this confirmation slip at the reception desk.\n" +
                        "3. In case of cancellation, please manage your booking via the patient portal at least 2 hours before the scheduled time.", normalFont);
                info.setSpacingAfter(40f);
                document.add(info);

                document.add(new Chunk(line));
                document.add(new Paragraph("\n"));

                // Footer
                Paragraph footer = new Paragraph("Healthcare Plus Hospital - Simplifying patient care with excellence.\nThank you for choosing us.", footerFont);
                footer.setAlignment(Element.ALIGN_CENTER);
                document.add(footer);

                document.close();
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error generating PDF Slip: " + e.getMessage());
        }
    }
}
