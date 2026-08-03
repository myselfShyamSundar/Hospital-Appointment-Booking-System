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

@WebServlet("/downloadPrescription")
public class DownloadPrescriptionServlet extends HttpServlet {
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
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied: You are not authorized to view this medical prescription.");
                return;
            }

            if (!"Completed".equals(appt.getStatus())) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Prescription is only available for Completed appointments.");
                return;
            }

            response.setContentType("application/pdf");
            response.setHeader("Content-disposition", "attachment; filename=Prescription_" + appt.getId() + ".pdf");

            try (OutputStream out = response.getOutputStream()) {
                Document document = new Document(PageSize.A4, 40, 40, 40, 40);
                PdfWriter.getInstance(document, out);
                document.open();

                // Fonts
                Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 22, new BaseColor(79, 70, 229)); // Indigo
                Font subTitleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 14, BaseColor.GRAY);
                Font headerFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, BaseColor.BLACK);
                Font normalFont = FontFactory.getFont(FontFactory.HELVETICA, 10, BaseColor.BLACK);
                Font prescriptionHeaderFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 14, new BaseColor(16, 185, 129)); // Emerald/Teal
                Font prescriptionContentFont = FontFactory.getFont(FontFactory.COURIER, 11, BaseColor.BLACK);
                Font footerFont = FontFactory.getFont(FontFactory.HELVETICA_OBLIQUE, 9, BaseColor.LIGHT_GRAY);

                // Hospital Branding Header
                Paragraph hospitalName = new Paragraph("HEALTHCARE PLUS HOSPITAL", titleFont);
                hospitalName.setAlignment(Element.ALIGN_CENTER);
                document.add(hospitalName);

                Paragraph hospitalAddress = new Paragraph("123 Wellness Blvd, Medical Center, Suite 500\nPhone: +1 (555) 019-2834 | Email: contact@healthcareplus.com", normalFont);
                hospitalAddress.setAlignment(Element.ALIGN_CENTER);
                document.add(hospitalAddress);
                
                document.add(new Paragraph("\n"));
                
                // Horizontal Line
                LineSeparator line = new LineSeparator();
                line.setLineColor(new BaseColor(226, 232, 240)); // Slate-200
                line.setLineWidth(1.5f);
                document.add(new Chunk(line));
                
                document.add(new Paragraph("\n"));

                // PDF Subtitle
                Paragraph docType = new Paragraph("OFFICIAL MEDICAL PRESCRIPTION", subTitleFont);
                docType.setAlignment(Element.ALIGN_CENTER);
                docType.setSpacingAfter(15f);
                document.add(docType);

                // Two columns or neat sections for Patient and Doctor Details
                Paragraph patientInfo = new Paragraph();
                patientInfo.add(new Chunk("PATIENT DETAILS\n", headerFont));
                patientInfo.add(new Chunk("Name: " + appt.getPatientName() + "\n", normalFont));
                patientInfo.add(new Chunk("Age: " + appt.getPatientAge() + " | Gender: " + appt.getPatientGender() + "\n", normalFont));
                patientInfo.add(new Chunk("Email: " + appt.getPatientEmail() + "\n", normalFont));
                patientInfo.setSpacingAfter(10f);
                document.add(patientInfo);

                Paragraph doctorInfo = new Paragraph();
                doctorInfo.add(new Chunk("CONSULTANT DETAILS\n", headerFont));
                doctorInfo.add(new Chunk("Doctor: Dr. " + appt.getDoctorName() + "\n", normalFont));
                doctorInfo.add(new Chunk("Specialization: " + appt.getDoctorSpecialization() + "\n", normalFont));
                doctorInfo.add(new Chunk("Date of Consultation: " + appt.getDate() + " | Time: " + appt.getTime() + "\n", normalFont));
                doctorInfo.setSpacingAfter(15f);
                document.add(doctorInfo);

                document.add(new Chunk(line));
                document.add(new Paragraph("\n"));

                // Prescription Rx Icon and notes
                Paragraph rxSymbol = new Paragraph("Rx / Prescription Details:", prescriptionHeaderFont);
                rxSymbol.setSpacingAfter(10f);
                document.add(rxSymbol);

                // Prescription Text block styled nicely
                Paragraph prescriptionText = new Paragraph(appt.getPrescription(), prescriptionContentFont);
                prescriptionText.setIndentationLeft(20f);
                prescriptionText.setSpacingAfter(40f);
                document.add(prescriptionText);

                document.add(new Chunk(line));
                document.add(new Paragraph("\n"));

                // Signature placeholder
                Paragraph signature = new Paragraph("Electronically Signed by\nDr. " + appt.getDoctorName() + "\nHealthcare Plus Specialist", normalFont);
                signature.setAlignment(Element.ALIGN_RIGHT);
                signature.setSpacingAfter(20f);
                document.add(signature);

                // Footer
                Paragraph footer = new Paragraph("This is an electronically generated medical prescription. No physical signature is required.\nPlease take prescribed medicines strictly under professional guidance.", footerFont);
                footer.setAlignment(Element.ALIGN_CENTER);
                document.add(footer);

                document.close();
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error generating PDF prescription: " + e.getMessage());
        }
    }
}
