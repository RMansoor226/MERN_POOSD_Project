/*
 * UCF-style university demo reseed.
 *
 * DESTRUCTIVE: clears application collections before inserting sample data.
 * Run from the project root:
 *   node seed/reseed.js
 *
 * Demo password for all seeded accounts: ucf123!
 * Student: metoo | student1 | student2 | student3 | student4 | student5
 * Instructor: instructor1 | instructor2 | instructor3
 * Advisor: advisor1 | Admin: admin1
 *
 * Courses and program structures are modeled after UCF's public catalog and
 * degree pages. This is representative demo data, not an official schedule,
 * catalog export, or degree audit. Instructor names and users are fictional.
 */
require('dotenv').config();
const mongoose = require('mongoose');
const {
  User, Department, Term, Course, Instructor, Section, Enrollment, Program
} = require('../models');

const url = process.env.MONGODB_URI || 'mongodb://localhost:27017/AppDB';
const PASSWORD = 'ucf123!';
const CATALOG_YEAR = 2026;

async function run() {
  if (process.env.NODE_ENV === 'production') {
    throw new Error('Refusing to reseed when NODE_ENV=production');
  }
  await mongoose.connect(url);

  // --- wipe -------------------------------------------------------------
  for (const legacy of ['cards', 'classes']) {
    try {
      await mongoose.connection.db.dropCollection(legacy);
    } catch (_) {
      /* absent */
    }
  }

  for (const M of [
    Enrollment, Section, Program, Course,
    Instructor, Term, Department, User
  ]) {
    await M.deleteMany({});
    await M.syncIndexes();
  }

  // --- departments -------------------------------------------------------
  const departmentData = [
    ['CS', 'Computer Science'],
    ['MATH', 'Mathematics'],
    ['FIN', 'Finance'],
    ['ECON', 'Economics'],
    ['ACCT', 'Accounting'],
    ['MGMT', 'Management'],
    ['MKTG', 'Marketing'],
    ['GEN', 'General Education']
  ];

  const departments = {};

  for (const [code, name] of departmentData) {
    departments[code] = await Department.create({ code, name });
  }

  // --- academic terms ----------------------------------------------------
  const fall26 = await Term.create({
    name: 'Fall 2026',
    year: 2026,
    season: 'fall',
    startDate: new Date('2026-08-24'),
    endDate: new Date('2026-12-12'),
    registrationOpens: new Date('2026-03-23'),
    registrationCloses: new Date('2026-08-28')
  });

  const spring27 = await Term.create({
    name: 'Spring 2027',
    year: 2027,
    season: 'spring',
    startDate: new Date('2027-01-11'),
    endDate: new Date('2027-04-30'),
    registrationOpens: new Date('2026-11-02'),
    registrationCloses: new Date('2027-01-22')
  });

  const fall27 = await Term.create({
    name: 'Fall 2027',
    year: 2027,
    season: 'fall',
    startDate: new Date('2027-08-23'),
    endDate: new Date('2027-12-11'),
    registrationOpens: new Date('2027-03-22'),
    registrationCloses: new Date('2027-08-27')
  });

  // --- courses -----------------------------------------------------------
  // Each entry: subject, number, title, credits, department code,
  // optional course attributes.

  const courseRows = [
    // Computer Science lower and upper division core
    ['COP','2500C','Concepts in Computer Science',3,'CS'],
    ['COP','3223C','Introduction to Programming with C',3,'CS'],
    ['COP','3330','Object-Oriented Programming',3,'CS'],
    ['COP','3502C','Computer Science I',3,'CS'],
    ['COP','3503C','Computer Science II',3,'CS'],
    ['COP','3402','Systems Software',3,'CS'],
    ['COT','3100C','Introduction to Discrete Structures',3,'CS'],
    ['COT','3960','Computer Science Foundation Exam',0,'CS'],
    ['COT','4210','Discrete Structures II',3,'CS'],
    ['CDA','3103C','Computer Logic and Organization',3,'CS'],
    ['CIS','3360','Security in Computing',3,'CS'],
    ['COP','4331C','Processes for Object-Oriented Software Development',3,'CS'],
    ['COP','4934','Senior Design I',3,'CS'],
    ['COP','4935','Senior Design II',3,'CS'],
    ['CAP','4611','Algorithms for Machine Learning',3,'CS'],
    ['CAP','4630','Introduction to Artificial Intelligence',3,'CS'],
    ['CAP','4453','Robot Vision',3,'CS'],
    ['CAP','4641','Natural Language Processing',3,'CS'],
    ['CAP','4053','AI for Game Programming',3,'CS'],
    ['CAP','4720','Computer Graphics',3,'CS'],
    ['COP','4020','Programming Languages I',3,'CS'],
    ['COP','4520','Concepts of Parallel and Distributed Processing',3,'CS'],
    ['COP','4600','Operating Systems',3,'CS'],
    ['COP','4710','Database Systems',3,'CS'],
    ['COT','4400','Tools for Algorithm Analysis',3,'CS'],
    ['COT','4500','Numerical Calculus',3,'CS'],
    ['CIS','3362','Cryptography and Information Security',3,'CS'],
    ['CEN','4360','Mobile Device Software Development',3,'CS'],
    ['CNT','4403','Network Security and Privacy',3,'CS'],

    // Mathematics
    ['MAC','1105C','College Algebra',3,'MATH'],
    ['MAC','1140C','Precalculus Algebra',3,'MATH'],
    ['MAC','1114C','College Trigonometry',3,'MATH'],
    ['MAC','2311C','Calculus I',4,'MATH',['GenEd-Math']],
    ['MAC','2312','Calculus II',4,'MATH'],
    ['MAC','2313','Calculus III',4,'MATH'],
    ['MAP','2302','Ordinary Differential Equations I',3,'MATH'],
    ['MAT','2200','Mapping Your Mathematical Future',1,'MATH'],
    ['MHF','3302','Logic and Proof in Mathematics',3,'MATH'],
    ['MAS','3105','Matrix and Linear Algebra',4,'MATH'],
    ['MAS','3106','Linear Algebra',4,'MATH'],
    ['MAA','4226C','Advanced Calculus I',4,'MATH'],
    ['MAS','4301','Abstract Algebra I',3,'MATH'],
    ['MAD','4203','Introduction to Combinatorics',3,'MATH'],
    ['MAD','4301','Introduction to Graph Theory',3,'MATH'],
    ['MAP','4103','Mathematical Modeling I',3,'MATH'],
    ['MAP','4112','Mathematical Foundations of Machine Learning and AI',3,'MATH'],
    ['MAP','4113','Probability, Random Processes and Applications',3,'MATH'],
    ['MAP','4384','Numerical Methods for Computational Sciences',3,'MATH'],
    ['MTG','4302','Introduction to Topology',3,'MATH'],
    ['STA','2023','Statistical Methods I',3,'MATH',['GenEd-Math']],
    ['STA','4321','Statistical Theory I',3,'MATH'],

    // Finance and business common core
    ['ECO','2013','Macroeconomics',3,'ECON'],
    ['ECO','2023','Microeconomics',3,'ECON'],
    ['ECO','3101','Intermediate Microeconomics',3,'ECON'],
    ['ECO','3203','Intermediate Macroeconomics',3,'ECON'],
    ['ACG','3173','Accounting for Decision Makers',3,'ACCT'],
    ['ACG','3131','Intermediate Financial Accounting I',3,'ACCT'],
    ['FIN','3403','Business Finance',3,'FIN'],
    ['FIN','3414','Intermediate Corporate Finance',3,'FIN'],
    ['FIN','4243','Debt and Money Markets',3,'FIN'],
    ['FIN','4504','Equity and Capital Markets',3,'FIN'],
    ['FIN','4424','Advanced Topics in Financial Management',3,'FIN'],
    ['FIN','3124','Introduction to Financial Planning and Wealth Management',3,'FIN'],
    ['FIN','4560','Applied Portfolio Management',3,'FIN'],
    ['FIN','4433','Venture Capital and Private Equity',3,'FIN'],
    ['FIN','4451','FinTech for Decision Makers',3,'FIN'],
    ['FIN','4604','International Financial Management',3,'FIN'],
    ['RMI','3011','Risk Management and Insurance',3,'FIN'],
    ['REE','4203','Commercial Real Estate Finance',3,'FIN'],
    ['REE','4303','Real Estate Investment Analysis',3,'FIN'],
    ['QMB','3200','Quantitative Business Tools II',3,'MGMT'],
    ['QMB','3602','Business Research for Decision Making',3,'MGMT'],
    ['MAN','3025','Management of Organizations',3,'MGMT'],
    ['MAN','4720','Strategic Management',3,'MGMT'],
    ['MAR','3023','Marketing',3,'MKTG'],
    ['MAR','3203','Supply Chain and Operations Management',3,'MKTG'],
    ['BUL','3130','Legal and Ethical Environment of Business',3,'MGMT'],
    ['GEB','3006','Introduction to Career Development and Financial Planning',3,'MGMT'],
    ['GEB','3005','Career Search Strategy',1,'MGMT'],
    ['GEB','4223','Business Interviewing Techniques',1,'MGMT'],
    ['GEB','4004','Executing Your Career Plan',1,'MGMT'],

    // General education / shared undergraduate courses
    ['ENC','1101','Composition I',3,'GEN'],
    ['ENC','1102','Composition II',3,'GEN'],
    ['ENC','3241','Writing for the Technical Professional',3,'GEN',['Writing Intensive']],
    ['ENC','3250','Professional Writing',3,'GEN',['Writing Intensive']],
    ['HUM','2020','Encountering the Humanities',3,'GEN'],
    ['SPC','1603C','Fundamentals of Technical Presentations',3,'GEN'],
    ['PHY','2048C','Physics I with Laboratory',4,'GEN'],
    ['PHY','2049C','Physics II with Laboratory',4,'GEN'],
    ['BSC','2010C','Biology I',4,'GEN'],
    ['BSC','2011C','Biology II',4,'GEN'],
    ['CHM','2045C','Chemistry Fundamentals I',4,'GEN'],
    ['CHM','2046','Chemistry Fundamentals II',3,'GEN']
  ];

  const courses = {};

  for (const row of courseRows) {
    const [
      subject,
      number,
      title,
      credits,
      deptCode,
      attributes = []
    ] = row;

    const course = await Course.create({
      subject,
      number,
      title,
      credits,
      departmentId: departments[deptCode]._id,
      attributes,
      description: `Representative UCF-style catalog course: ${title}.`
    });

    courses[`${subject}${number}`] = course;
  }

  // --- prerequisites -----------------------------------------------------
  // Prerequisites are assigned after all courses exist, so references are valid.

  const prereq = async (
      code,
      requiredCodes,
      minGrade = 'C',
      prereqText = ''
  ) => {
    const doc = courses[code];

    if (!doc) {
      throw new Error(`Missing course for prerequisite mapping: ${code}`);
    }

    const leaves = requiredCodes.map(requiredCode => {
      if (!courses[requiredCode]) {
        throw new Error(`Missing prerequisite course: ${requiredCode}`);
      }

      return {
        courseId: courses[requiredCode]._id,
        minGrade
      };
    });

    await Course.updateOne(
        { _id: doc._id },
        {
          $set: {
            prereqs: leaves.length === 1
                ? leaves[0]
                : { op: 'AND', items: leaves },
            ...(prereqText ? { prereqText } : {})
          }
        }
    );
  };

  await prereq('COP3502C', ['COP3223C']);
  await prereq('COP3503C', ['COP3502C','COP3330']);
  await prereq('COP3402', ['COP3502C','CDA3103C']);
  await prereq('COT3100C', ['MAC2311C']);
  await prereq('COT4210', ['COP3503C']);
  await prereq(
      'COP4331C',
      ['COP3503C','COT3960'],
      'C',
      'Junior standing; Foundation Exam required'
  );
  await prereq(
      'COP4934',
      ['COP3402','COT3960'],
      'C',
      'COP4331C is a corequisite'
  );
  await prereq('COP4935', ['COP4934']);

  await prereq('MAC2312', ['MAC2311C']);
  await prereq('MAC2313', ['MAC2312']);
  await prereq('MAP2302', ['MAC2313']);
  await prereq('MAS3105', ['MAC2312']);
  await prereq('MAS3106', ['MAC2312']);
  await prereq('MAA4226C', ['MAC2313']);
  await prereq('MHF3302', ['MAC2311C','MAC2312']);
  await prereq('MAS4301', ['MAS3106']);

  await prereq('FIN3414', ['FIN3403']);
  await prereq('FIN4243', ['FIN3403']);
  await prereq('FIN4504', ['FIN3414']);
  await prereq('FIN4424', ['FIN3414']);
  await prereq('FIN4560', ['FIN3414','FIN4504']);
  await prereq('FIN4433', ['FIN4504']);
  await prereq('FIN4451', ['FIN3403']);
  await prereq('REE4203', ['FIN3403']);
  await prereq('REE4303', ['FIN3403']);
  await prereq('MAN4720', ['MAN3025']);

  // --- fictional sample instructors and accounts -------------------------
  const instructorSpecs = [
    ['Alex','Rivera','alex.rivera','Professor','CS'],
    ['Morgan','Chen','morgan.chen','Associate Professor','CS'],
    ['Taylor','Brooks','taylor.brooks','Assistant Professor','CS'],
    ['Jordan','Patel','jordan.patel','Associate Professor','MATH'],
    ['Casey','Nguyen','casey.nguyen','Professor','MATH'],
    ['Avery','Johnson','avery.johnson','Assistant Professor','MATH'],
    ['Riley','Carter','riley.carter','Professor','FIN'],
    ['Drew','Wilson','drew.wilson','Associate Professor','FIN'],
    ['Quinn','Harris','quinn.harris','Assistant Professor','FIN'],
    ['Jamie','Lopez','jamie.lopez','Lecturer','ECON'],
    ['Skyler','Reed','skyler.reed','Lecturer','ACCT'],
    ['Emerson','Price','emerson.price','Lecturer','MGMT'],
    ['Parker','Kim','parker.kim','Lecturer','MKTG'],
    ['Reese','Morgan','reese.morgan','Lecturer','GEN']
  ];

  const instructors = [];

  for (let i = 0; i < instructorSpecs.length; i++) {
    const [
      firstName,
      lastName,
      login,
      title,
      deptCode
    ] = instructorSpecs[i];

    const user = await User.create({
      firstName,
      lastName,
      login: i === 0
          ? 'instructor1'
          : i === 1
              ? 'instructor2'
              : i === 2
                  ? 'instructor3'
                  : `faculty_${login}`,
      password: PASSWORD,
      role: 'instructor'
    });

    const instructor = await Instructor.create({
      userId: user._id,
      firstName,
      lastName,
      email: `${login}@example.edu`,
      title,
      departmentId: departments[deptCode]._id
    });

    instructors.push(instructor);
  }

  const facultyByDept = {};

  instructorSpecs.forEach((spec, i) => {
    const deptCode = spec[4];
    (facultyByDept[deptCode] ||= []).push(instructors[i]);
  });

  // --- sample student / advisor / administrator accounts ---------------
  const students = [];

  const studentSpecs = [
    ['Me','Too','metoo','CS'],
    ['Sam','One','student1','CS'],
    ['Sky','Two','student2','MATH'],
    ['Robin','Three','student3','FIN'],
    ['Devon','Four','student4','CS'],
    ['Finley','Five','student5','MATH'],
    ['Harper','Six','student6','FIN'],
    ['Rowan','Seven','student7','CS'],
    ['Cameron','Eight','student8','FIN']
  ];

  for (const [
    firstName,
    lastName,
    login,
    majorCode
  ] of studentSpecs) {
    students.push(await User.create({
      firstName,
      lastName,
      login,
      password: PASSWORD,
      role: 'student'
    }));
  }

  await User.create({
    firstName: 'Ada',
    lastName: 'Advisor',
    login: 'advisor1',
    password: PASSWORD,
    role: 'advisor'
  });

  await User.create({
    firstName: 'Root',
    lastName: 'Admin',
    login: 'admin1',
    password: PASSWORD,
    role: 'admin'
  });

  // --- sections across terms --------------------------------------------
  // All courses receive a Spring 2027 section.
  // Schedules are synthetic and intended for registration UI/demo data.

  let crn = 27001;
  const sectionByTermCourse = {};

  const days = [
    ['M','W'],
    ['T','R'],
    ['M','W','F'],
    ['T'],
    ['R']
  ];

  const meeting = (
      daySet,
      start,
      duration,
      building,
      room
  ) => ({
    days: daySet,
    startMinute: start,
    endMinute: start + duration,
    building,
    room
  });

  const createSection = async (
      course,
      term,
      sectionNumber,
      instructorList,
      slot,
      options = {}
  ) => {
    const daySet = days[slot % days.length];
    const start = [540, 630, 720, 810, 900][slot % 5];

    const section = await Section.create({
      courseId: course._id,
      termId: term._id,
      sectionNumber,
      crn: String(crn++),
      instructorIds: instructorList.map(x => x._id),
      meetings: options.online
          ? []
          : [
            meeting(
                daySet,
                start,
                50,
                ['HEC','MSB','CB1','ENG','MAP'][slot % 5],
                String(101 + slot % 30)
            )
          ],
      modality: options.online
          ? 'online'
          : options.hybrid
              ? 'hybrid'
              : 'in-person',
      capacity: options.capacity || 40,
      enrolledCount: options.enrolledCount || 0,
      waitlistCapacity: options.waitlistCapacity ?? 8,
      waitlistCount: options.waitlistCount || 0,
      status: options.status || 'open'
    });

    sectionByTermCourse[`${term._id}:${course.code}`] = section;
    return section;
  };

  // Spring 2027: one section for every course.
  for (let i = 0; i < courseRows.length; i++) {
    const course = Object.values(courses)[i];
    const deptCode = courseRows[i][4];
    const faculty = facultyByDept[deptCode] || instructors;
    const facultyPick = faculty[i % faculty.length];

    await createSection(
        course,
        spring27,
        '0001',
        [facultyPick],
        i,
        {
          online: i % 11 === 0,
          hybrid: i % 13 === 0,
          capacity: i % 9 === 0 ? 24 : 40
        }
    );
  }

  // Fall 2026: historical sections for representative core courses.
  const fallCodes = [
    'MAC2311C',
    'COP3223C',
    'COP3502C',
    'COP3503C',
    'COT3100C',
    'CDA3103C',
    'FIN3403',
    'ACG3173',
    'MAN3025',
    'MAR3023',
    'STA2023',
    'ENC1101'
  ];

  for (let i = 0; i < fallCodes.length; i++) {
    const course = courses[fallCodes[i]];
    const deptCode = courseRows.find(
        r => `${r[0]}${r[1]}` === fallCodes[i]
    )[4];

    const faculty = facultyByDept[deptCode] || instructors;

    await createSection(
        course,
        fall26,
        '0001',
        [faculty[i % faculty.length]],
        i,
        {
          status: 'closed',
          capacity: 40,
          enrolledCount: 24
        }
    );
  }

  // Fall 2027: future sections, including a full section.
  for (let i = 0; i < 18; i++) {
    const course = Object.values(courses)[i];
    const deptCode = courseRows[i][4];
    const faculty = facultyByDept[deptCode] || instructors;

    await createSection(
        course,
        fall27,
        '0001',
        [faculty[i % faculty.length]],
        i,
        {
          capacity: i === 3 ? 2 : 40,
          enrolledCount: i === 3 ? 2 : 0,
          waitlistCapacity: 8,
          waitlistCount: i === 3 ? 2 : 0
        }
    );
  }

  // --- enrollments / degree audit history -------------------------------
  const enroll = (student, section, status, grade) => ({
    studentId: student._id,
    sectionId: section._id,
    courseId: section.courseId,
    termId: section.termId,
    status,
    ...(grade ? { grade } : {})
  });

  const historical = [
    ['metoo','MAC2311C','A'],
    ['metoo','COP3223C','B'],
    ['student1','ENC1101','A'],
    ['student1','COP3223C','B'],
    ['student2','MAC2311C','B'],
    ['student2','STA2023','A'],
    ['student3','ECO2013','A'],
    ['student3','ECO2023','B'],
    ['student4','COP3502C','B'],
    ['student4','COT3100C','A'],
    ['student5','MAC2311C','A'],
    ['student5','MAC2312','B'],
    ['student6','FIN3403','B'],
    ['student6','ACG3173','A'],
    ['student7','CDA3103C','B'],
    ['student7','COP3503C','B'],
    ['student8','MAN3025','A'],
    ['student8','MAR3023','B']
  ];

  const loginToStudent = Object.fromEntries(
      studentSpecs.map((s, i) => [s[2], students[i]])
  );

  const enrollments = [];

  for (const [login, code, grade] of historical) {
    const section = sectionByTermCourse[`${fall26._id}:${code}`];

    if (section) {
      enrollments.push(
          enroll(loginToStudent[login], section, 'completed', grade)
      );
    }
  }

  const springCodes = [
    ['metoo','COP3502C'],
    ['metoo','COT3100C'],
    ['student1','COP3503C'],
    ['student2','MAC2313'],
    ['student3','FIN3403'],
    ['student4','COP4331C'],
    ['student5','MAS3105'],
    ['student6','FIN3414'],
    ['student7','COP3402'],
    ['student8','FIN4504']
  ];

  for (const [login, code] of springCodes) {
    const section = sectionByTermCourse[`${spring27._id}:${code}`];

    if (section) {
      enrollments.push(
          enroll(loginToStudent[login], section, 'enrolled')
      );
    }
  }

  const fullSection =
      sectionByTermCourse[`${fall27._id}:COP3502C`];

  if (fullSection) {
    enrollments.push(
        enroll(loginToStudent.student1, fullSection, 'enrolled'),
        enroll(loginToStudent.student2, fullSection, 'enrolled'),
        enroll(loginToStudent.metoo, fullSection, 'waitlisted')
    );
  }

  if (enrollments.length) {
    await Enrollment.create(enrollments);
  }

  // --- degree programs ---------------------------------------------------
  const ids = (...codes) => codes.map(code => {
    if (!courses[code]) {
      throw new Error(`Program references missing course: ${code}`);
    }
    return courses[code]._id;
  });

  // Computer Science B.S.
  const csProgram = await Program.create({
    name: 'Computer Science',
    type: 'major',
    degree: 'BS',
    departmentId: departments.CS._id,
    catalogYear: CATALOG_YEAR,
    totalCredits: 120,
    requirements: [
      {
        name: 'Basic CS Core',
        rule: 'all',
        courseIds: ids(
            'COP3330',
            'COT3100C',
            'CDA3103C',
            'CIS3360',
            'COP3502C',
            'COP3503C',
            'COP3402',
            'COT4210',
            'COP4331C',
            'COT3960'
        )
      },
      {
        name: 'AI / ML / NLP / Robotics elective',
        rule: 'anyN',
        n: 1,
        courseIds: ids(
            'CAP4611',
            'CAP4630',
            'CAP4453',
            'CAP4641'
        )
      },
      {
        name: 'Technical electives',
        rule: 'minCredits',
        credits: 18,
        filter: {
          subject: 'COP',
          minLevel: 4000
        }
      },
      {
        name: 'Writing requirement',
        rule: 'anyN',
        n: 1,
        courseIds: ids('ENC3241','ENC3250')
      },
      {
        name: 'Math / Statistics elective',
        rule: 'anyN',
        n: 1,
        courseIds: ids(
            'MAC2313',
            'MAP2302',
            'MAS3105',
            'MAS3106',
            'STA4321'
        )
      },
      {
        name: 'Senior Design',
        rule: 'all',
        courseIds: ids('COP4934','COP4935')
      },
      {
        name: 'Calculus and Statistics',
        rule: 'all',
        courseIds: ids('MAC2311C','MAC2312','STA2023')
      }
    ]
  });

  // Mathematics B.S.
  const mathProgram = await Program.create({
    name: 'Mathematics',
    type: 'major',
    degree: 'BS',
    departmentId: departments.MATH._id,
    catalogYear: CATALOG_YEAR,
    totalCredits: 120,
    requirements: [
      {
        name: 'Mathematics advanced core',
        rule: 'all',
        courseIds: ids(
            'MAT2200',
            'MAA4226C',
            'MAS3105',
            'MAS3106',
            'MAS4301',
            'MHF3302'
        )
      },
      {
        name: 'Calculus and differential equations',
        rule: 'all',
        courseIds: ids(
            'MAC2311C',
            'MAC2312',
            'MAC2313',
            'MAP2302'
        )
      },
      {
        name: 'Science sequence',
        rule: 'all',
        courseIds: ids('PHY2048C','PHY2049C')
      },
      {
        name: 'Restricted math electives',
        rule: 'minCredits',
        credits: 18,
        filter: {
          minLevel: 4000
        }
      },
      {
        name: 'Additional upper-level electives',
        rule: 'minCredits',
        credits: 24
      }
    ]
  });

  // Finance B.S.B.A.
  const financeProgram = await Program.create({
    name: 'Finance',
    type: 'major',
    degree: 'BSBA',
    departmentId: departments.FIN._id,
    catalogYear: CATALOG_YEAR,
    totalCredits: 120,
    requirements: [
      {
        name: 'Primary business core',
        rule: 'all',
        courseIds: ids(
            'FIN3403',
            'MAN3025',
            'MAR3023',
            'QMB3200',
            'ACG3173'
        )
      },
      {
        name: 'Secondary business core',
        rule: 'all',
        courseIds: ids(
            'GEB3006',
            'GEB3005',
            'BUL3130',
            'MAR3203',
            'GEB4223',
            'GEB4004',
            'QMB3602'
        )
      },
      {
        name: 'Finance major courses',
        rule: 'all',
        courseIds: ids(
            'FIN3414',
            'FIN4243',
            'FIN4504',
            'FIN4424'
        )
      },
      {
        name: 'Finance and restricted electives',
        rule: 'minCredits',
        credits: 9,
        courseIds: ids(
            'FIN3124',
            'RMI3011',
            'FIN4560',
            'FIN4433',
            'FIN4451',
            'FIN4604',
            'ACG3131',
            'ECO3101',
            'REE4203',
            'REE4303'
        )
      },
      {
        name: 'Business capstone',
        rule: 'all',
        courseIds: ids('MAN4720')
      }
    ]
  });

  // --- student major declarations ---------------------------------------
  await User.updateOne(
      { _id: students[0]._id },
      {
        $set: {
          declarations: [
            {
              programId: csProgram._id,
              catalogYear: CATALOG_YEAR
            }
          ]
        }
      }
  );

  await User.updateOne(
      { _id: students[2]._id },
      {
        $set: {
          declarations: [
            {
              programId: mathProgram._id,
              catalogYear: CATALOG_YEAR
            }
          ]
        }
      }
  );

  await User.updateOne(
      { _id: students[3]._id },
      {
        $set: {
          declarations: [
            {
              programId: financeProgram._id,
              catalogYear: CATALOG_YEAR
            }
          ]
        }
      }
  );

  // --- final counts ------------------------------------------------------
  const counts = {};

  for (const [name, M] of Object.entries({
    User,
    Department,
    Term,
    Course,
    Instructor,
    Section,
    Enrollment,
    Program
  })) {
    counts[name] = await M.countDocuments();
  }

  console.log('UCF-style reseed complete:', counts);
  console.log(
      `Demo password: ${PASSWORD}; student: metoo; instructor: instructor1; advisor: advisor1; admin: admin1`
  );
}

run()
    .catch(err => {
      console.error('Reseed failed:', err);
      process.exitCode = 1;
    })
    .finally(() => mongoose.disconnect());