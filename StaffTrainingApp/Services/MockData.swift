import Foundation

/// Seed data for the demo build. Mirrors the shape the real Backend API (Section 7 of the
/// Technical Design Document) would return, so the mock services can later be swapped for
/// URLSession-backed implementations without changing any view or view model code.
enum MockData {

    // MARK: Users

    static let staffUser = User(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
        name: "Jamie Ngata",
        email: "staff@ljelectrical.co.nz",
        role: .staff,
        avatarInitials: "JN",
        team: "Field Services",
        createdAt: Date(timeIntervalSinceNow: -60 * 60 * 24 * 120)
    )

    static let managerUser = User(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
        name: "Priya Patel",
        email: "manager@ljelectrical.co.nz",
        role: .manager,
        avatarInitials: "PP",
        team: "Field Services",
        createdAt: Date(timeIntervalSinceNow: -60 * 60 * 24 * 400)
    )

    static let adminUser = User(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
        name: "Xu (Sonny) Nie",
        email: "admin@ljelectrical.co.nz",
        role: .admin,
        avatarInitials: "SN",
        team: "Head Office",
        createdAt: Date(timeIntervalSinceNow: -60 * 60 * 24 * 500)
    )

    static let teammates: [User] = [
        User(id: UUID(), name: "Mele Tupou", email: "mele.t@ljelectrical.co.nz", role: .staff, avatarInitials: "MT", team: "Field Services", createdAt: Date()),
        User(id: UUID(), name: "Aroha Wiremu", email: "aroha.w@ljelectrical.co.nz", role: .staff, avatarInitials: "AW", team: "Field Services", createdAt: Date()),
        User(id: UUID(), name: "Dinesh Kumar", email: "dinesh.k@ljelectrical.co.nz", role: .staff, avatarInitials: "DK", team: "Field Services", createdAt: Date()),
        User(id: UUID(), name: "Chloe Anderson", email: "chloe.a@ljelectrical.co.nz", role: .staff, avatarInitials: "CA", team: "Installations", createdAt: Date()),
    ]

    static let allUsers: [User] = [staffUser, managerUser, adminUser] + teammates

    // MARK: Courses

    static let courses: [Course] = [
        makeElectricalSafetyCourse(),
        makeWorkingAtHeightsCourse(),
        makeManualHandlingCourse(),
        makeWiringComplianceCourse(),
        makeCustomerServiceCourse(),
    ]

    // MARK: - Course builders

    private static func makeElectricalSafetyCourse() -> Course {
        let courseId = UUID(uuidString: "10000000-0000-0000-0000-000000000001")!

        let quiz = Quiz(
            id: UUID(),
            passThreshold: 80,
            questions: [
                Question(id: UUID(), text: "Before working on any circuit, you must first:", type: .mcq,
                         options: ["Assume it is safe", "Isolate and test the circuit is de-energised", "Ask a colleague to check later", "Wear gloves only"],
                         correctAnswer: "Isolate and test the circuit is de-energised"),
                Question(id: UUID(), text: "A Safe Work Method Statement (SWMS) is required for high-risk electrical work.", type: .trueFalse,
                         options: ["True", "False"], correctAnswer: "True"),
                Question(id: UUID(), text: "Which PPE is mandatory when working on live switchboards?", type: .mcq,
                         options: ["Insulated gloves and arc-rated clothing", "Sandals", "No PPE required", "A hi-vis vest only"],
                         correctAnswer: "Insulated gloves and arc-rated clothing"),
            ]
        )

        return Course(
            id: courseId,
            title: "Electrical Safety Induction",
            summary: "Mandatory induction covering isolation procedures, PPE, and safe work practices for all field staff.",
            category: .compliance,
            isPublished: true,
            estimatedMinutes: 35,
            modules: [
                CourseModule(id: UUID(), courseId: courseId, title: "Introduction to Electrical Safety", order: 1, type: .video,
                             content: ContentAsset(id: UUID(), body: "Overview of electrical hazards on site and LJ Electrical's safety-first approach.", durationSeconds: 240),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Isolation & Lock-Out Tag-Out Procedure", order: 2, type: .text,
                             content: ContentAsset(id: UUID(), body: sampleLessonText(topic: "isolation and lock-out tag-out procedures"), durationSeconds: nil),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Site Safety Standards", order: 3, type: .pdf,
                             content: ContentAsset(id: UUID(), body: sampleDocumentText(topic: "LJ Electrical Site Safety Standard"), durationSeconds: nil),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Safety Knowledge Check", order: 4, type: .text,
                             content: ContentAsset(id: UUID(), body: "Complete the quiz below to finish this course.", durationSeconds: nil),
                             quiz: quiz),
            ]
        )
    }

    private static func makeWorkingAtHeightsCourse() -> Course {
        let courseId = UUID(uuidString: "10000000-0000-0000-0000-000000000002")!
        let quiz = Quiz(
            id: UUID(),
            passThreshold: 80,
            questions: [
                Question(id: UUID(), text: "A harness must be inspected:", type: .mcq,
                         options: ["Once a year", "Before every use", "Only after a fall", "Never, it's maintenance-free"],
                         correctAnswer: "Before every use"),
                Question(id: UUID(), text: "Working at heights rules apply from 3 metres or higher on this site.", type: .trueFalse,
                         options: ["True", "False"], correctAnswer: "True"),
            ]
        )
        return Course(
            id: courseId,
            title: "Working at Heights",
            summary: "Fall protection, harness use, and ladder safety for elevated electrical work.",
            category: .safety,
            isPublished: true,
            estimatedMinutes: 25,
            modules: [
                CourseModule(id: UUID(), courseId: courseId, title: "Working at Heights Overview", order: 1, type: .video,
                             content: ContentAsset(id: UUID(), body: "Common causes of fall incidents and how to prevent them.", durationSeconds: 200),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Fall Protection Equipment", order: 2, type: .text,
                             content: ContentAsset(id: UUID(), body: sampleLessonText(topic: "harnesses, anchor points, and fall-arrest systems"), durationSeconds: nil),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Heights Knowledge Check", order: 3, type: .text,
                             content: ContentAsset(id: UUID(), body: "Complete the quiz below to finish this course.", durationSeconds: nil),
                             quiz: quiz),
            ]
        )
    }

    private static func makeManualHandlingCourse() -> Course {
        let courseId = UUID(uuidString: "10000000-0000-0000-0000-000000000003")!
        let quiz = Quiz(
            id: UUID(),
            passThreshold: 70,
            questions: [
                Question(id: UUID(), text: "When lifting a heavy cable drum, you should:", type: .mcq,
                         options: ["Bend your back and lift quickly", "Keep your back straight and lift with your legs", "Twist while lifting", "Lift alone regardless of weight"],
                         correctAnswer: "Keep your back straight and lift with your legs"),
            ]
        )
        return Course(
            id: courseId,
            title: "Manual Handling",
            summary: "Safe lifting techniques to prevent strain and injury on site.",
            category: .safety,
            isPublished: true,
            estimatedMinutes: 15,
            modules: [
                CourseModule(id: UUID(), courseId: courseId, title: "Safe Lifting Techniques", order: 1, type: .video,
                             content: ContentAsset(id: UUID(), body: "Demonstration of correct lifting posture and team-lifting technique.", durationSeconds: 150),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Manual Handling Knowledge Check", order: 2, type: .text,
                             content: ContentAsset(id: UUID(), body: "Complete the quiz below to finish this course.", durationSeconds: nil),
                             quiz: quiz),
            ]
        )
    }

    private static func makeWiringComplianceCourse() -> Course {
        let courseId = UUID(uuidString: "10000000-0000-0000-0000-000000000004")!
        let quiz = Quiz(
            id: UUID(),
            passThreshold: 80,
            questions: [
                Question(id: UUID(), text: "All domestic wiring work must comply with:", type: .mcq,
                         options: ["AS/NZS 3000 Wiring Rules", "Personal preference", "The client's opinion", "No specific standard"],
                         correctAnswer: "AS/NZS 3000 Wiring Rules"),
                Question(id: UUID(), text: "A Certificate of Compliance (CoC) is required for all prescribed electrical work.", type: .trueFalse,
                         options: ["True", "False"], correctAnswer: "True"),
            ]
        )
        return Course(
            id: courseId,
            title: "NZ Wiring Rules & Compliance",
            summary: "AS/NZS 3000 refresher and Certificate of Compliance requirements for licensed electrical work.",
            category: .compliance,
            isPublished: true,
            estimatedMinutes: 30,
            modules: [
                CourseModule(id: UUID(), courseId: courseId, title: "NZ Wiring Rules Overview", order: 1, type: .video,
                             content: ContentAsset(id: UUID(), body: "Key changes and refreshers on AS/NZS 3000 compliance.", durationSeconds: 260),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Compliance Checklist", order: 2, type: .pdf,
                             content: ContentAsset(id: UUID(), body: sampleDocumentText(topic: "Certificate of Compliance Checklist"), durationSeconds: nil),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Compliance Knowledge Check", order: 3, type: .text,
                             content: ContentAsset(id: UUID(), body: "Complete the quiz below to finish this course.", durationSeconds: nil),
                             quiz: quiz),
            ]
        )
    }

    private static func makeCustomerServiceCourse() -> Course {
        let courseId = UUID(uuidString: "10000000-0000-0000-0000-000000000005")!
        let quiz = Quiz(
            id: UUID(),
            passThreshold: 70,
            questions: [
                Question(id: UUID(), text: "When a client raises a complaint, the first step is to:", type: .mcq,
                         options: ["Argue your case immediately", "Listen and acknowledge their concern", "Ignore it", "Transfer blame to another team"],
                         correctAnswer: "Listen and acknowledge their concern"),
            ]
        )
        return Course(
            id: courseId,
            title: "Customer Service Essentials",
            summary: "Communicating professionally with clients on-site and handling complaints.",
            category: .roleSpecific,
            isPublished: true,
            estimatedMinutes: 20,
            modules: [
                CourseModule(id: UUID(), courseId: courseId, title: "Communicating with Clients", order: 1, type: .video,
                             content: ContentAsset(id: UUID(), body: "Best practices for on-site client communication.", durationSeconds: 180),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Handling Complaints", order: 2, type: .text,
                             content: ContentAsset(id: UUID(), body: sampleLessonText(topic: "de-escalating and resolving client complaints"), durationSeconds: nil),
                             quiz: nil),
                CourseModule(id: UUID(), courseId: courseId, title: "Customer Service Knowledge Check", order: 3, type: .text,
                             content: ContentAsset(id: UUID(), body: "Complete the quiz below to finish this course.", durationSeconds: nil),
                             quiz: quiz),
            ]
        )
    }

    // MARK: - Notifications

    static func notifications(for userId: UUID) -> [AppNotification] {
        [
            AppNotification(id: UUID(), userId: userId, kind: .reminder,
                             title: "Training due soon",
                             message: "\"Working at Heights\" is due for completion this week.",
                             sentAt: Date(timeIntervalSinceNow: -60 * 60 * 3), readAt: nil),
            AppNotification(id: UUID(), userId: userId, kind: .newContent,
                             title: "New course available",
                             message: "\"NZ Wiring Rules & Compliance\" has been added to your training.",
                             sentAt: Date(timeIntervalSinceNow: -60 * 60 * 26), readAt: nil),
            AppNotification(id: UUID(), userId: userId, kind: .certificate,
                             title: "Certificate issued",
                             message: "You earned a certificate for \"Manual Handling\".",
                             sentAt: Date(timeIntervalSinceNow: -60 * 60 * 24 * 6), readAt: Date(timeIntervalSinceNow: -60 * 60 * 24 * 5)),
        ]
    }

    // MARK: - Filler text

    private static func sampleLessonText(topic: String) -> String {
        """
        This lesson covers \(topic). Read through the material below, then continue to the next module.

        Key points:
        • Always follow LJ Electrical's documented safety procedures before starting work.
        • Report any hazards or near-misses to your supervisor immediately.
        • When in doubt, stop work and ask — no task is so urgent it can't be done safely.
        • This content is supplied and maintained by LJ Electrical's training administrators.

        Take your time reviewing this material — you'll be asked to confirm your understanding \
        in the knowledge check at the end of this course.
        """
    }

    private static func sampleDocumentText(topic: String) -> String {
        """
        \(topic.uppercased())

        Document Reference: LJE-DOC-\(Int.random(in: 100...999))
        Last Reviewed: LJ Electrical H&S Committee

        1. Purpose
        This document sets out the minimum standard all LJ Electrical staff and contractors must
        follow while on client sites.

        2. Scope
        Applies to all field service, installation, and maintenance personnel.

        3. Requirements
        • Complete a site-specific risk assessment before starting work.
        • Use only approved, tagged, and tested equipment.
        • Maintain a tidy and hazard-free work area at all times.
        • Escalate any non-compliance to your site supervisor without delay.

        4. Acknowledgement
        Completing this module confirms you have read and understood this document.
        """
    }
}
