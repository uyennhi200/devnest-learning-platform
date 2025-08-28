// com.poly.service.QuizExcelService

package com.poly.service;

import com.poly.entity.Question; // Đảm bảo import đúng entity Question của bạn
import com.poly.entity.Course; // Cần import Course để thiết lập mối quan hệ
import com.poly.repository.CourseRepository; // Cần inject CourseRepository để tìm Course
import com.poly.repository.QuestionRepository;
import java.util.stream.Collectors;

import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Service
public class QuizExcelService {

    @Autowired
    private CourseRepository courseRepository;

    private QuestionService questionService;
    @Autowired
    private QuestionRepository questionRepository;

    // Column indices for import/export
    private static final int COL_QUESTION_ID = 0; // Cột mới cho ID
    private static final int COL_QUESTION_CONTENT = 1;
    private static final int COL_OPTION_A = 2;
    private static final int COL_OPTION_B = 3;
    private static final int COL_OPTION_C = 4;
    private static final int COL_OPTION_D = 5;
    private static final int COL_CORRECT_ANSWER = 6;


    // ... (exportQuestionsToExcel giữ nguyên hoặc điều chỉnh để xuất ID nếu muốn)
    // Để giữ cho việc nhập/xuất đơn giản, chúng ta vẫn không xuất ID trong export
    public byte[] exportQuestionsToExcel(List<Question> questions) throws IOException {
    Workbook workbook = new XSSFWorkbook();
    Sheet sheet = workbook.createSheet("Questions");

    // Header
    Row header = sheet.createRow(0);
    header.createCell(0).setCellValue("ID câu hỏi");
    header.createCell(1).setCellValue("Nội dung câu hỏi");
    header.createCell(2).setCellValue("Đáp án A");
    header.createCell(3).setCellValue("Đáp án B");
    header.createCell(4).setCellValue("Đáp án C");
    header.createCell(5).setCellValue("Đáp án D");
    header.createCell(6).setCellValue("Đáp án đúng");

    // Data
    int rowIdx = 1;
    for (Question q : questions) {
        Row row = sheet.createRow(rowIdx++);
        row.createCell(0).setCellValue(q.getID_cau_hoi() != null ? q.getID_cau_hoi().toString() : "");
        row.createCell(1).setCellValue(q.getNoi_dung_cau_hoi());
        row.createCell(2).setCellValue(q.getDap_an_a());
        row.createCell(3).setCellValue(q.getDap_an_b());
        row.createCell(4).setCellValue(q.getDap_an_c());
        row.createCell(5).setCellValue(q.getDap_an_d());
        row.createCell(6).setCellValue(q.getDap_an_dung());
    }

    // Ghi workbook ra ByteArrayOutputStream
    try (java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream()) {
        workbook.write(bos);
        workbook.close();
        return bos.toByteArray();
    }
}



    /**
     * Nhập danh sách câu hỏi từ một file Excel, hỗ trợ cập nhật nếu ID tồn tại.
     * Định dạng file Excel dự kiến:
     * Cột 0 (A): ID_cau_hoi (Để trống hoặc 0 nếu là câu hỏi mới)
     * Cột 1 (B): Nội Dung Câu Hỏi
     * Cột 2 (C): Đáp Án A
     * Cột 3 (D): Đáp Án B
     * Cột 4 (E): Đáp Án C
     * Cột 5 (F): Đáp Án D
     * Cột 6 (G): Đáp Án Đúng
     *
     * @param inputStream InputStream của file Excel.
     * @param courseId ID của khóa học mà các câu hỏi này sẽ thuộc về.
     * @return Danh sách các đối tượng Question đã được phân tích cú pháp từ file Excel.
     * @throws IOException Nếu có lỗi xảy ra trong quá trình đọc file.
     * @throws IllegalArgumentException Nếu ID khóa học không hợp lệ hoặc dữ liệu không đủ.
     */
    public List<Question> importQuestionsFromExcel(InputStream inputStream, Long courseId) throws IOException {
        // Sử dụng Map để lưu trữ các câu hỏi theo nội dung,
        // đảm bảo tính duy nhất và hỗ trợ cập nhật
        Map<String, Question> uniqueQuestions = new HashMap<>();

        Optional<Course> courseOptional = courseRepository.findById(courseId);
        if (courseOptional.isEmpty()) {
            throw new IllegalArgumentException("Không tìm thấy khóa học với ID: " + courseId);
        }
        Course course = courseOptional.get();

        Workbook workbook = new XSSFWorkbook(inputStream);
        Sheet sheet = workbook.getSheetAt(0);
        Iterator<Row> rowIterator = sheet.iterator();

        if (rowIterator.hasNext()) {
            rowIterator.next(); // Bỏ qua hàng tiêu đề
        }

        DataFormatter dataFormatter = new DataFormatter();

        while (rowIterator.hasNext()) {
            Row currentRow = rowIterator.next();
            if (isRowEmpty(currentRow)) {
                continue;
            }

            String noiDungCauHoi = dataFormatter.formatCellValue(currentRow.getCell(COL_QUESTION_CONTENT)).trim();
            String dapAnA = dataFormatter.formatCellValue(currentRow.getCell(COL_OPTION_A)).trim();
            String dapAnB = dataFormatter.formatCellValue(currentRow.getCell(COL_OPTION_B)).trim();
            String dapAnC = dataFormatter.formatCellValue(currentRow.getCell(COL_OPTION_C)).trim();
            String dapAnD = dataFormatter.formatCellValue(currentRow.getCell(COL_OPTION_D)).trim();
            String dapAnDung = dataFormatter.formatCellValue(currentRow.getCell(COL_CORRECT_ANSWER)).trim();

            // Xác thực cơ bản
            if (noiDungCauHoi.isEmpty() || dapAnDung.isEmpty()) {
                System.err.println("Bỏ qua hàng " + (currentRow.getRowNum() + 1) + " do thiếu nội dung câu hỏi hoặc đáp án đúng.");
                continue;
            }
            if (!dapAnDung.equals(dapAnA) && !dapAnDung.equals(dapAnB) && !dapAnDung.equals(dapAnC) && !dapAnDung.equals(dapAnD)) {
                System.err.println("Bỏ qua hàng " + (currentRow.getRowNum() + 1) + " do đáp án đúng không khớp với bất kỳ đáp án nào.");
                continue;
            }

            Question question = new Question();
            question.setNoi_dung_cau_hoi(noiDungCauHoi);
            question.setDap_an_a(dapAnA);
            question.setDap_an_b(dapAnB);
            question.setDap_an_c(dapAnC);
            question.setDap_an_d(dapAnD);
            question.setDap_an_dung(dapAnDung);
            question.setCourse(course);

            // Kiểm tra xem câu hỏi đã tồn tại trong map chưa
            if (uniqueQuestions.containsKey(noiDungCauHoi)) {
                // Nếu đã có, có thể bạn muốn cập nhật nó với dữ liệu mới
                System.out.println("Cảnh báo: Phát hiện câu hỏi trùng lặp trong file Excel. Cập nhật câu hỏi có nội dung: " + noiDungCauHoi);
                uniqueQuestions.put(noiDungCauHoi, question);
            } else {
                // Nếu chưa, thêm câu hỏi mới vào map
                uniqueQuestions.put(noiDungCauHoi, question);
            }
        }

        workbook.close();
        // Trả về danh sách các giá trị từ map
        return new ArrayList<>(uniqueQuestions.values());
    }

    private boolean isRowEmpty(Row row) {
        if (row == null) {
            return true;
        }
        // Kiểm tra cell đầu tiên để tránh lỗi khi row không có cell nào
        if (row.getFirstCellNum() == -1) {
            return true;
        }
        for (int cellNum = row.getFirstCellNum(); cellNum < row.getLastCellNum(); cellNum++) {
            Cell cell = row.getCell(cellNum);
            if (cell != null && cell.getCellType() != CellType.BLANK && !cell.toString().trim().isEmpty()) {
                return false;
            }
        }
        return true;
    }
    @Autowired // Hoặc setter thủ công nếu muốn rõ ràng hơn
    public void setQuestionService(QuestionService questionService) {
        this.questionService = questionService;
    }
}