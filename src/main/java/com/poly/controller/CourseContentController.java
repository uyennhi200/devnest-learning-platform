package com.poly.controller;

import com.poly.entity.Category;
import com.poly.entity.Course;
import com.poly.entity.Video; // Import Video entity
import com.poly.repository.CourseRepository;
import com.poly.repository.QuestionRepository;
import com.poly.repository.VideoRepository;
import com.poly.entity.Question; // Import Question entity
import com.poly.service.CourseService;
import com.poly.service.VideoService; // Import VideoService
import com.poly.service.QuestionService; // Import QuestionService
import com.poly.service.QuizExcelService;
import com.poly.service.VideoExcelService;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute; // For @ModelAttribute
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping; // For @PostMapping
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes; // For RedirectAttributes
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType; // Import MediaType
import org.springframework.http.HttpStatus;

import java.io.IOException;
import java.util.List; // For List type if not already imported

@Controller
@RequestMapping("/course-content") // Base path for this controller
public class CourseContentController {

    @Autowired
    private CourseService courseService;

    @Autowired
    private VideoService videoService; // Autowire VideoService

    @Autowired
    private QuestionService questionService; // Autowire QuestionService

    @Autowired
    private QuestionRepository questionRepository;
    @Autowired
    private QuizExcelService quizExcelService;
    @Autowired
    private VideoExcelService videoExcelService;
    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private VideoRepository videoRepository;

    // --- Course Content Page Display ---
    private String validateQuestion(Question question) {
        String a = question.getDap_an_a() != null ? question.getDap_an_a().trim() : "";
        String b = question.getDap_an_b() != null ? question.getDap_an_b().trim() : "";
        String c = question.getDap_an_c() != null ? question.getDap_an_c().trim() : "";
        String d = question.getDap_an_d() != null ? question.getDap_an_d().trim() : "";
        String correct = question.getDap_an_dung() != null ? question.getDap_an_dung().trim() : "";

        // 1. Kiểm tra đáp án đúng có nằm trong A, B, C, D không
        if (correct.isEmpty() ||
                (!correct.equalsIgnoreCase(a) &&
                        !correct.equalsIgnoreCase(b) &&
                        !correct.equalsIgnoreCase(c) &&
                        !correct.equalsIgnoreCase(d))) {
            return "❌ Đáp án đúng phải trùng khớp với một trong các đáp án A, B, C, D.";
        }

        // 2. Kiểm tra trùng đáp án (A, B, C, D phải khác nhau)
        if (a.equalsIgnoreCase(b))
            return "❌ Đáp án A và B không được trùng nhau.";
        if (a.equalsIgnoreCase(c))
            return "❌ Đáp án A và C không được trùng nhau.";
        if (a.equalsIgnoreCase(d))
            return "❌ Đáp án A và D không được trùng nhau.";
        if (b.equalsIgnoreCase(c))
            return "❌ Đáp án B và C không được trùng nhau.";
        if (b.equalsIgnoreCase(d))
            return "❌ Đáp án B và D không được trùng nhau.";
        if (c.equalsIgnoreCase(d))
            return "❌ Đáp án C và D không được trùng nhau.";

        return null; // Hợp lệ
    }

    @GetMapping("/{courseId}")
    public String showCourseContent(@PathVariable("courseId") Long courseId, Model model) {
        Course course = courseService.findById(courseId);

        if (course == null) {
            return "redirect:/Crud_Course?error=courseNotFound";
        }
        model.addAttribute("course", course);
        model.addAttribute("videos", videoService.findByCourseID_khoa_hoc(courseId));
        model.addAttribute("questions", questionService.findByCourseID_khoa_hoc(courseId));

        model.addAttribute("newVideo", new Video());
        model.addAttribute("newQuestion", new Question());

        return "course_content";
    }
    // --- Video CRUD Operations ---

    // Method to handle adding a new video
    @PostMapping("/{courseId}/videos/add")
    public String addVideo(@PathVariable Long courseId,
            @ModelAttribute Video newVideo,
            RedirectAttributes redirectAttrs) {
        boolean exists = videoRepository.existsByCourseIdAndTenVideoIgnoreCase(courseId, newVideo.getTen_video());
        if (exists) {
            redirectAttrs.addFlashAttribute("error", "Tên video đã tồn tại!");
            return "redirect:/course-content/" + courseId;
        }
        newVideo.setCourse(courseRepository.findById(courseId).orElseThrow());
        videoRepository.save(newVideo);
        redirectAttrs.addFlashAttribute("message", "Thêm video thành công!");
        return "redirect:/course-content/" + courseId;
    }

    @PostMapping("/{courseId}/videos/update")
    public String updateVideo(@PathVariable("courseId") Long courseId,
                              @ModelAttribute Video video,
                              RedirectAttributes redirectAttributes) {

        Course course = courseService.findById(courseId);
        if (course == null) {
            redirectAttributes.addFlashAttribute("errorMessage", "Course not found.");
            return "redirect:/Crud_Course";
        }

        Video existingVideo = videoService.findById(video.getID_video());
        if (existingVideo == null || !existingVideo.getCourse().getID_khoa_hoc().equals(courseId)) {
            redirectAttributes.addFlashAttribute("errorMessage", "Video not found or does not belong to this course.");
            return "redirect:/course-content/" + courseId + "#video-tab";
        }

        // ✅ Kiểm tra trùng tên video khi update
        boolean isDuplicate = videoRepository.existsByCourseIdAndTenVideoIgnoreCaseAndIdNot(
                courseId, video.getTen_video(), video.getID_video());
        if (isDuplicate) {
            redirectAttributes.addFlashAttribute("errorMessage", "❌ Tên video đã tồn tại trong khóa học này!");
            redirectAttributes.addFlashAttribute("videoToUpdate", video);
            return "redirect:/course-content/" + courseId + "#video-tab";
        }

        video.setCourse(course);
        videoService.save(video);
        redirectAttributes.addFlashAttribute("successMessage", "Video updated successfully!");
        return "redirect:/course-content/" + courseId + "#video-tab";
    }


    // Method to handle deleting a video
    @GetMapping("/{courseId}/videos/delete/{videoId}")
    public String deleteVideo(@PathVariable Long courseId,
            @PathVariable Long videoId,
            RedirectAttributes redirectAttrs) {
        if (videoRepository.existsById(videoId)) {
            videoRepository.deleteById(videoId);
            redirectAttrs.addFlashAttribute("message", "Xóa video thành công!");
        } else {
            redirectAttrs.addFlashAttribute("error", "Video không tồn tại!");
        }
        return "redirect:/course-content/" + courseId;
    }
    // ...existing code...

    // Method to handle importing videos from an Excel file
    @PostMapping("/{courseId}/videos/import")
    public String importVideos(@PathVariable Long courseId,
            @RequestParam("file") MultipartFile file,
            RedirectAttributes redirectAttributes) {
        if (file.isEmpty()) {
            redirectAttributes.addFlashAttribute("error", "Vui lòng chọn một file Excel để tải lên.");
            return "redirect:/course-content/" + courseId + "#video-tab";
        }

        try {
            List<Video> importedVideos = videoExcelService.importVideosFromExcel(file.getInputStream(), courseId);
            if (importedVideos == null || importedVideos.isEmpty()) {
                redirectAttributes.addFlashAttribute("error", "Không có video nào được import từ file Excel.");
                return "redirect:/course-content/" + courseId + "#video-tab";
            }

            int added = 0;
            int skipped = 0;

            for (Video video : importedVideos) {
                if (!videoRepository.existsByCourseIdAndTenVideoIgnoreCase(courseId, video.getTen_video())) {
                    video.setID_video(null);
                    video.setCourse(courseRepository.findById(courseId).orElseThrow());
                    videoRepository.save(video);
                    added++;
                } else {
                    skipped++;
                }
            }

            redirectAttributes.addFlashAttribute("message",
                    "Đã nhập " + added + " video (bỏ qua " + skipped + " video trùng) từ file Excel.");
        } catch (IOException e) {
            redirectAttributes.addFlashAttribute("error", "Lỗi khi đọc file Excel: " + e.getMessage());
        } catch (IllegalArgumentException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("error", "Đã xảy ra lỗi khi nhập video: " + e.getMessage());
            e.printStackTrace();
        }
        return "redirect:/course-content/" + courseId + "#video-tab";
    }

    @GetMapping("/{courseId}/videos/export")
    public ResponseEntity<byte[]> exportVideos(@PathVariable Long courseId) {
        List<Video> videos = videoService.findByCourseID_khoa_hoc(courseId);
        try {
            byte[] excelBytes = videoExcelService.exportVideosToExcel(videos);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
            String filename = "danh_sach_video_khoa_hoc_" + courseId + ".xlsx";
            headers.setContentDispositionFormData("attachment", filename);
            headers.setCacheControl("must-revalidate, post-check=0, pre-check=0");

            return ResponseEntity.ok()
                    .headers(headers)
                    .body(excelBytes);

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(null);
        }
    }

    // --- Question CRUD Operations ---

    // Method to handle adding a new question
    @PostMapping("/{courseId}/questions/add")
    public String addQuestion(@PathVariable("courseId") Long courseId,
            @ModelAttribute Question question,
            RedirectAttributes redirectAttributes) {
        Course course = courseService.findById(courseId);
        if (course == null) {
            redirectAttributes.addFlashAttribute("errorMessage", "Course not found.");
            return "redirect:/Crud_Course";
        }

        String error = validateQuestion(question);
        if (error != null) {
            redirectAttributes.addFlashAttribute("errorMessage", error);
            redirectAttributes.addFlashAttribute("questionToAdd", question);
            return "redirect:/course-content/" + courseId + "#quiz-tab";
        }

        question.setCourse(course);
        questionService.save(question);
        redirectAttributes.addFlashAttribute("successMessage", "Thêm câu hỏi thành công!");
        return "redirect:/course-content/" + courseId + "#quiz-tab";
    }

    @PostMapping("/{courseId}/questions/update")
    public String updateQuestion(@PathVariable("courseId") Long courseId,
                                 @ModelAttribute Question question,
                                 RedirectAttributes redirectAttributes) {
        Course course = courseService.findById(courseId);
        if (course == null) {
            redirectAttributes.addFlashAttribute("errorMessage", "Course not found.");
            return "redirect:/Crud_Course";
        }

        Question existingQuestion = questionService.findById(question.getID_cau_hoi());
        if (existingQuestion == null || !existingQuestion.getCourse().getID_khoa_hoc().equals(courseId)) {
            redirectAttributes.addFlashAttribute("errorMessage",
                    "Question not found or does not belong to this course.");
            return "redirect:/course-content/" + courseId + "#quiz-tab";
        }

        // ✅ Kiểm tra trùng nội dung với các câu hỏi khác
        boolean isDuplicate = questionRepository.existsByCourseIdAndNoiDungCauHoiIgnoreCaseAndIdNot(
                courseId, question.getNoi_dung_cau_hoi(), question.getID_cau_hoi());
        if (isDuplicate) {
            redirectAttributes.addFlashAttribute("errorMessage", "❌ Nội dung câu hỏi đã tồn tại trong khóa học này!");
            redirectAttributes.addFlashAttribute("questionToUpdate", question);
            return "redirect:/course-content/" + courseId + "#quiz-tab";
        }

        // ✅ Validate đáp án
        String error = validateQuestion(question);
        if (error != null) {
            redirectAttributes.addFlashAttribute("errorMessage", error);
            redirectAttributes.addFlashAttribute("questionToUpdate", question);
            return "redirect:/course-content/" + courseId + "#quiz-tab";
        }

        question.setCourse(course);
        questionService.save(question);
        redirectAttributes.addFlashAttribute("successMessage", "Cập nhật câu hỏi thành công!");
        return "redirect:/course-content/" + courseId + "#quiz-tab";
    }

    @GetMapping("/{courseId}/questions/delete/{questionId}")
    public String deleteQuestion(@PathVariable Long courseId,
            @PathVariable Long questionId,
            RedirectAttributes redirectAttrs) {
        if (questionRepository.existsById(questionId)) {
            questionRepository.deleteById(questionId);
            redirectAttrs.addFlashAttribute("message", "Xóa câu hỏi thành công!");
        } else {
            redirectAttrs.addFlashAttribute("error", "Câu hỏi không tồn tại!");
        }
        return "redirect:/course-content/" + courseId + "#quiz-tab";
    }
    //  Excel Import/Export for Quiz Questions

    @PostMapping("/{courseId}/questions/import")
    public String importQuizQuestions(@PathVariable Long courseId,
            @RequestParam("file") MultipartFile file,
            RedirectAttributes redirectAttributes) {
        if (file.isEmpty()) {
            redirectAttributes.addFlashAttribute("error", "Vui lòng chọn một file Excel để tải lên.");
            return "redirect:/course-content/" + courseId + "#quiz-tab";
        }
        try {
            List<Question> importedQuestions = quizExcelService.importQuestionsFromExcel(file.getInputStream(),
                    courseId);

            if (importedQuestions == null || importedQuestions.isEmpty()) {
                redirectAttributes.addFlashAttribute("error", "Không có câu hỏi nào được import từ file Excel.");
                return "redirect:/course-content/" + courseId + "#quiz-tab";
            }

            int added = 0;
            int skipped = 0;
            int invalid = 0;

            for (Question q : importedQuestions) {
                // Kiểm tra trùng nội dung câu hỏi
                boolean exists = questionRepository.existsByCourseIdAndNoiDungCauHoiIgnoreCase(courseId,
                        q.getNoi_dung_cau_hoi());

                // Kiểm tra validate (đáp án không trùng, đáp án đúng hợp lệ)
                String error = validateQuestion(q);

                if (!exists && error == null) {
                    q.setID_cau_hoi(null);
                    q.setCourse(courseRepository.findById(courseId).orElseThrow());
                    questionRepository.save(q);
                    added++;
                } else {
                    if (exists)
                        skipped++;
                    if (error != null)
                        invalid++;
                }
            }

            redirectAttributes.addFlashAttribute("message",
                    "✅ Đã nhập " + added + " câu hỏi. " +
                            "⏭ Bỏ qua " + skipped + " câu hỏi trùng. " +
                            "❌ Bỏ qua " + invalid + " câu hỏi không hợp lệ (đáp án trùng hoặc đáp án đúng sai).");

        } catch (IOException e) {
            redirectAttributes.addFlashAttribute("error", "Lỗi khi đọc file Excel: " + e.getMessage());
        } catch (IllegalArgumentException e) {
            redirectAttributes.addFlashAttribute("error", "Lỗi dữ liệu: " + e.getMessage());
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("error", "Đã xảy ra lỗi khi nhập câu hỏi: " + e.getMessage());
            e.printStackTrace();
        }
        return "redirect:/course-content/" + courseId + "#quiz-tab";
    }

    @GetMapping("/{courseId}/questions/export")
    public ResponseEntity<byte[]> exportQuizQuestions(@PathVariable Long courseId) {
        List<Question> questions = questionRepository.findQuestionsByCourseId(courseId);

        try {
            byte[] excelBytes = quizExcelService.exportQuestionsToExcel(questions);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
            String filename = "cau_hoi_quiz_khoa_hoc_" + courseId + ".xlsx";
            headers.setContentDispositionFormData("attachment", filename);
            headers.setCacheControl("must-revalidate, post-check=0, pre-check=0");

            return ResponseEntity.ok()
                    .headers(headers)
                    .body(excelBytes);

        } catch (IOException e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body(null);
        }
    }
}