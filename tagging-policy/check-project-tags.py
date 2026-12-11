"""Validate the Project tag on a fictional inventory. Runs entirely offline."""
import sys
import unittest


SAMPLE = {
    "A": {"Project": "alpha"},
    "B": {"Owner": "platform-team"},
    "C": {},
    "D": {"Project": "   "},
    "E": {"project": "alpha"},
}


def project_status(tags):
    """Check exact key case and a nonblank Project value."""
    if "Project" in tags:
        return "valid" if tags["Project"].strip() else "blank"
    if any(key.casefold() == "project" for key in tags):
        return "wrong key case"
    return "missing"


class ProjectTagTests(unittest.TestCase):
    def test_valid(self):
        self.assertEqual(project_status(SAMPLE["A"]), "valid")

    def test_missing_with_other_tags(self):
        self.assertEqual(project_status(SAMPLE["B"]), "missing")

    def test_never_tagged_fixture(self):
        self.assertEqual(project_status(SAMPLE["C"]), "missing")

    def test_blank(self):
        self.assertEqual(project_status(SAMPLE["D"]), "blank")

    def test_case_mismatch(self):
        self.assertEqual(project_status(SAMPLE["E"]), "wrong key case")


if __name__ == "__main__":
    if sys.argv[1:] == ["--test"]:
        unittest.main(argv=[sys.argv[0]], verbosity=2)
    elif not sys.argv[1:]:
        print("Fictional inventory | Project key check")
        for instance, tags in SAMPLE.items():
            print(f"{instance}: {project_status(tags)}")
    else:
        sys.exit(f"Usage: {sys.argv[0]} [--test]")
